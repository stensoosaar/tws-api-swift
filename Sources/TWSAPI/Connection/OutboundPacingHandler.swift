//
//  OutboundPacingHandler.swift
//  tws-api-swift
//
//  Created by Sten Soosaar on 01.12.2026.
//

import NIOCore


/// Limits how fast messages are written to the socket by keeping a minimum gap between them.
///
/// TWS drops clients that send more than 50 messages per second, and does not document whether a
/// burst within one second is tolerated. This handler therefore never bursts: it sits in the pipeline
/// between the caller and the socket, queues every outbound write in order, and writes the next one
/// only when at least `minInterval` has passed since the previous one. With a gap of `1 / limit`
/// seconds, no span of one second can hold more than `limit` messages.
///
/// - Order is kept: writes leave strictly in the order they arrived (one queue, no priorities).
/// - The gap is measured from the time each message was actually written, not from when it was
///   planned. A late timer can only slow the stream down, never squeeze messages closer together.
/// - After a quiet spell the next message goes out at once; only the one after it has to wait.
/// - Every message is flushed on its own, so the socket sees one write per message.
/// - The write promise completes when the message is really written, so a caller that `await`s
///   `Connection.sendRequest(_:)` waits for its turn.
/// - When the channel goes inactive or the handler is removed, every queued write fails with
///   `ConnectionError.connectionLost`, so no caller is left waiting.
///
/// All state is touched on the channel's event loop only.
final class OutboundPacingHandler: ChannelDuplexHandler, @unchecked Sendable {

	typealias InboundIn = ByteBuffer
	typealias InboundOut = ByteBuffer
	typealias OutboundIn = ByteBuffer
	typealias OutboundOut = ByteBuffer

	private let minInterval: TimeAmount
	private let maxPending: Int?

	/// Messages waiting for their turn, oldest first.
	private var pending = CircularBuffer<(buffer: ByteBuffer, promise: EventLoopPromise<Void>?)>()
	/// The earliest moment the next message may be written. `nil` until the first write.
	private var nextAllowed: NIODeadline?
	private var timer: Scheduled<Void>?
	private var context: ChannelHandlerContext?

	/// - Parameters:
	///   - minInterval: The least time between two writes. Zero or less lets everything through
	///     at once.
	///   - maxPending: How many messages may wait. A write that finds the queue full fails with
	///     `ConnectionError.outboundQueueFull`. `nil` means no cap.
	init(minInterval: TimeAmount, maxPending: Int? = nil) {
		self.minInterval = minInterval
		self.maxPending = maxPending.map { max(1, $0) }
	}

	// MARK: - Lifecycle

	func handlerAdded(context: ChannelHandlerContext) {
		self.context = context
	}

	func handlerRemoved(context: ChannelHandlerContext) {
		failAll(with: ConnectionError.connectionLost)
		self.context = nil
	}

	func channelInactive(context: ChannelHandlerContext) {
		failAll(with: ConnectionError.connectionLost)
		context.fireChannelInactive()
	}

	// MARK: - Outbound

	func write(context: ChannelHandlerContext, data: NIOAny, promise: EventLoopPromise<Void>?) {
		if let maxPending, pending.count >= maxPending {
			promise?.fail(ConnectionError.outboundQueueFull)
			return
		}
		pending.append((unwrapOutboundIn(data), promise))
		drain(context: context)
	}

	/// Messages are flushed one by one as they are released, so a flush from above has nothing to do.
	func flush(context: ChannelHandlerContext) {}

	// MARK: - Pacing

	/// Writes the next queued message if the gap since the previous one has passed. Otherwise
	/// schedules itself for the moment it has.
	private func drain(context: ChannelHandlerContext) {
		guard timer == nil else { return }
		let loop = context.eventLoop

		while let next = pending.first {
			let now = loop.now

			if let nextAllowed, nextAllowed > now {
				timer = loop.scheduleTask(deadline: nextAllowed) { [weak self] in
					guard let self, let context = self.context else { return }
					self.timer = nil
					self.drain(context: context)
				}
				return
			}

			pending.removeFirst()
			nextAllowed = now + minInterval
			context.write(wrapOutboundOut(next.buffer), promise: next.promise)
			context.flush()
		}
	}

	private func failAll(with error: Error) {
		timer?.cancel()
		timer = nil
		let waiting = pending
		pending.removeAll()
		nextAllowed = nil
		for item in waiting {
			item.promise?.fail(error)
		}
	}
}
