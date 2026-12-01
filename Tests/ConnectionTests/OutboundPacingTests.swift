import Testing
import NIOCore
import NIOEmbedded
@testable import TWSAPI

/// Sits behind the pacing handler (closer to the socket) and notes when each message gets through.
/// Message `n` is a buffer holding the Int32 `n`.
private final class WriteRecorder: ChannelOutboundHandler, @unchecked Sendable {
	typealias OutboundIn = ByteBuffer
	typealias OutboundOut = ByteBuffer

	private(set) var times: [NIODeadline] = []
	private(set) var ids: [Int32] = []

	func write(context: ChannelHandlerContext, data: NIOAny, promise: EventLoopPromise<Void>?) {
		var buffer = unwrapOutboundIn(data)
		ids.append(buffer.readInteger(as: Int32.self) ?? -1)
		times.append(context.eventLoop.now)
		context.write(data, promise: promise)
	}
}

/// Collects how a write future ended, since an embedded event loop cannot be waited on.
private final class Outcome: @unchecked Sendable {
	var result: Result<Void, Error>?

	init(_ future: EventLoopFuture<Void>) {
		future.whenComplete { self.result = $0 }
	}

	var succeeded: Bool {
		if case .success = result { return true }
		return false
	}

	var failure: ConnectionError? {
		if case .failure(let error) = result { return error as? ConnectionError }
		return nil
	}
}

@Suite("OutboundPacingHandler")
struct OutboundPacingHandlerTests {

	private let gap: TimeAmount = .milliseconds(20)

	private func makeChannel(
		minInterval: TimeAmount? = nil,
		maxPending: Int? = nil
	) throws -> (EmbeddedChannel, WriteRecorder) {
		let channel = EmbeddedChannel()
		let recorder = WriteRecorder()
		// Outbound writes travel from the tail to the head, so the pacing handler (added last)
		// sees them first and the recorder sees what it lets through.
		try channel.pipeline.syncOperations.addHandler(recorder)
		try channel.pipeline.syncOperations.addHandler(
			OutboundPacingHandler(minInterval: minInterval ?? gap, maxPending: maxPending)
		)
		return (channel, recorder)
	}

	private func message(_ id: Int32, on channel: EmbeddedChannel) -> ByteBuffer {
		var buffer = channel.allocator.buffer(capacity: 4)
		buffer.writeInteger(id)
		return buffer
	}

	@discardableResult
	private func send(_ count: Int, on channel: EmbeddedChannel, startingAt first: Int32 = 0) -> [Outcome] {
		(0..<count).map { offset in
			Outcome(channel.writeAndFlush(message(first + Int32(offset), on: channel)))
		}
	}

	/// Moves the embedded clock forward in small steps, so every timer fires close to its deadline.
	private func advance(_ channel: EmbeddedChannel, by total: TimeAmount, step: TimeAmount = .milliseconds(1)) {
		var elapsed: TimeAmount = .zero
		while elapsed < total {
			channel.embeddedEventLoop.advanceTime(by: step)
			elapsed = elapsed + step
		}
	}

	/// The most writes that fall inside any half-open span of length `window`.
	private func mostInAnyWindow(_ times: [NIODeadline], window: TimeAmount) -> Int {
		var best = 0
		var start = 0
		for end in times.indices {
			while times[end] - times[start] >= window {
				start += 1
			}
			best = max(best, end - start + 1)
		}
		return best
	}

	@Test("the first message goes out at once, a burst behind it is held back")
	func noBurst() throws {
		let (channel, recorder) = try makeChannel()
		let outcomes = send(120, on: channel)

		#expect(recorder.ids == [0])
		#expect(outcomes[0].succeeded)
		#expect(outcomes.dropFirst().allSatisfy { $0.result == nil })
	}

	@Test("every message is sent, in order, and no two are closer than the gap")
	func gapAndOrder() throws {
		let (channel, recorder) = try makeChannel()
		let outcomes = send(120, on: channel)
		advance(channel, by: .seconds(3))

		#expect(recorder.ids == Array(0..<120))
		#expect(outcomes.allSatisfy { $0.succeeded })
		for (earlier, later) in zip(recorder.times, recorder.times.dropFirst()) {
			#expect(later - earlier >= gap)
		}
	}

	@Test("a 20 ms gap never lets more than 50 messages into any second")
	func fiftyPerSecond() throws {
		let (channel, recorder) = try makeChannel(minInterval: .milliseconds(20))
		send(230, on: channel)
		advance(channel, by: .seconds(6))

		#expect(recorder.ids.count == 230)
		#expect(mostInAnyWindow(recorder.times, window: .seconds(1)) <= 50)
	}

	@Test("the next message waits for the gap, not longer")
	func waitsExactlyTheGap() throws {
		let (channel, recorder) = try makeChannel(minInterval: .milliseconds(20))
		send(2, on: channel)
		#expect(recorder.ids == [0])

		advance(channel, by: .milliseconds(19))
		#expect(recorder.ids == [0])

		advance(channel, by: .milliseconds(2))
		#expect(recorder.ids == [0, 1])
	}

	@Test("messages sent while others are waiting join the end of the queue")
	func laterMessagesQueueBehind() throws {
		let (channel, recorder) = try makeChannel()
		send(5, on: channel, startingAt: 0)
		advance(channel, by: .milliseconds(30))
		send(3, on: channel, startingAt: 100)
		advance(channel, by: .seconds(1))

		#expect(recorder.ids == [0, 1, 2, 3, 4, 100, 101, 102])
	}

	@Test("after a quiet spell the next message goes out at once, the one after it waits")
	func recoversAfterIdle() throws {
		let (channel, recorder) = try makeChannel()
		send(3, on: channel, startingAt: 0)
		advance(channel, by: .seconds(1))
		#expect(recorder.ids == [0, 1, 2])

		send(2, on: channel, startingAt: 10)
		#expect(recorder.ids == [0, 1, 2, 10])
		advance(channel, by: .milliseconds(25))
		#expect(recorder.ids == [0, 1, 2, 10, 11])
	}

	@Test("a zero gap lets everything through at once")
	func zeroGap() throws {
		let (channel, recorder) = try makeChannel(minInterval: .zero)
		send(100, on: channel)

		#expect(recorder.ids == Array(0..<100))
	}

	@Test("when the channel goes inactive, waiting messages fail with connectionLost and nothing more is written")
	func inactiveFailsPending() throws {
		let (channel, recorder) = try makeChannel()
		let outcomes = send(5, on: channel)
		#expect(recorder.ids == [0])

		channel.pipeline.fireChannelInactive()

		for outcome in outcomes.dropFirst() {
			guard case .connectionLost? = outcome.failure else {
				Issue.record("expected connectionLost, got \(String(describing: outcome.result))")
				continue
			}
		}

		advance(channel, by: .seconds(1))
		#expect(recorder.ids == [0])
	}

	@Test("a full queue fails the new message and keeps the waiting ones")
	func queueCap() throws {
		let (channel, recorder) = try makeChannel(maxPending: 2)
		let outcomes = send(5, on: channel)
		// 0 went straight out, 1 and 2 wait, 3 and 4 found the queue full.
		guard case .outboundQueueFull? = outcomes[3].failure,
			  case .outboundQueueFull? = outcomes[4].failure else {
			Issue.record("expected outboundQueueFull for the last two messages")
			return
		}

		advance(channel, by: .seconds(1))
		#expect(recorder.ids == [0, 1, 2])
	}

	@Test("the gap is 1.05 s divided by the rate, rounded up")
	func pacingInterval() {
		#expect(Connection.pacingInterval(forRate: 50) == .milliseconds(21))
		#expect(Connection.pacingInterval(forRate: 1) == .milliseconds(1050))
		#expect(Connection.pacingInterval(forRate: 100) == .nanoseconds(10_500_000))
		#expect(Connection.pacingInterval(forRate: 0) == .milliseconds(1050))
		#expect(Connection.pacingInterval(forRate: 7) == .nanoseconds(150_000_000))
		// 1.05 s / 11 is not a whole number of nanoseconds: the gap rounds up, never down.
		#expect(Connection.pacingInterval(forRate: 11) == .nanoseconds(95_454_546))
	}

	@Test("configuration defaults to 50 per second with no queue cap, and clamps")
	func configuration() {
		let config = Connection.Configuration(host: "127.0.0.1", port: 4002)
		#expect(config.maxMessagesPerSecond == 50)
		#expect(config.maxPendingMessages == nil)

		let custom = Connection.Configuration(
			host: "127.0.0.1", port: 4002, maxMessagesPerSecond: 0, maxPendingMessages: -5
		)
		#expect(custom.maxMessagesPerSecond == 1)
		#expect(custom.maxPendingMessages == 1)

		let off = Connection.Configuration(host: "127.0.0.1", port: 4002, maxMessagesPerSecond: nil)
		#expect(off.maxMessagesPerSecond == nil)
	}
}
