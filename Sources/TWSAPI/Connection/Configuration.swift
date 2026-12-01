//
//  Configuration.swift
//  tws-api-swift
//
//  Created by Sten Soosaar on 16.02.2026.
//

import Foundation


public extension Connection{
	
	struct Configuration: Sendable {
		
		public let host: String
		public let port: Int
		public let capabilities: String?
		public let options: String?
		public let acceptedVersions: ClosedRange<ServerVersion>
		
		/// What happens when the socket to the gateway breaks after the API was up.
		public let reconnect: ReconnectPolicy
		
		/// Seconds one connect attempt (TCP, handshake and API start together) may take.
		public let connectTimeout: TimeInterval

		/// The most messages written to the socket per second. TWS disconnects clients that send
		/// more than 50 per second, which is why this is the default. Messages are spaced evenly, with
		/// no bursts (about 21 ms apart for 50), wait in one queue and go out in the order they were
		/// sent. `nil` turns pacing off.
		public let maxMessagesPerSecond: Int?

		/// How many messages may wait for their turn before `sendRequest` starts throwing
		/// `ConnectionError.outboundQueueFull`. `nil` means no cap. Only used when pacing is on.
		public let maxPendingMessages: Int?

		public init(
			host: String,
			port: Int,
			capabilities: String? = nil,
			options: String? = nil,
			reconnect: ReconnectPolicy = .default,
			connectTimeout: TimeInterval = 15,
			maxMessagesPerSecond: Int? = 50,
			maxPendingMessages: Int? = nil
		) {
			self.host = host
			self.port = port
			self.capabilities = capabilities
			self.options = options
			self.reconnect = reconnect
			self.connectTimeout = max(1, connectTimeout)
			self.maxMessagesPerSecond = maxMessagesPerSecond.map { max(1, $0) }
			self.maxPendingMessages = maxPendingMessages.map { max(1, $0) }
			acceptedVersions = ServerVersion.protobuf ... ServerVersion.config
		}
		
		public enum ConnectionType{
			case gateway
			case workstation
			
			var paperTradingPort: Int{
				switch self {
				case .gateway: return 4002
				case .workstation: return 7497
				}
			}
			
			var livePort: Int{
				switch self {
				case .gateway: return 4001
				case .workstation: return 7496
				}
			}
			
		}
		
		public static func simulated(_ type:ConnectionType)->Connection.Configuration{
			return Connection.Configuration(
				host: "127.0.0.1",
				port: type.paperTradingPort,
				capabilities: nil,
				options: nil
			)
		}
		
		public static func live(_ type:ConnectionType)->Connection.Configuration{
			return Connection.Configuration(
				host: "127.0.0.1",
				port: type.livePort,
				capabilities: nil,
				options: nil
			)
		}
		
	}
	
}
