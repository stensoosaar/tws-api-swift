# Getting started

Install the package, enable the API in TWS or IB Gateway, and fetch your first contract.

## Requirements

- IB Gateway or Trader Workstation, running and logged in.
- Swift 6.3+ and macOS 26+.
- In TWS or Gateway: **Global Configuration › API › Settings › Enable ActiveX and Socket Clients**.

Two-factor authentication happens in TWS or Gateway when you log in. The library only ever sees the local socket.

## Add the package

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/stensoosaar/tws-api-swift.git", branch: "main")
],
targets: [
    .target(name: "MyTarget", dependencies: [
        .product(name: "TWSAPI", package: "tws-api-swift")
    ])
]
```

`import TWSAPI` also re-exports `TWSModels`, so the `IBPB…` types are available without a second import.

## First request

```swift
import TWSAPI

let api = Connection(id: 100, with: .simulated(.gateway))
try await api.connect()

var contract = IBPBContract()
contract.symbol = "AAPL"
contract.type = .stock
contract.exchange = "SMART"
contract.currency = "USD"

var request = IBPBContractDataRequest()
request.reqID = 1
request.contract = contract
try await api.sendRequest(request)

messageLoop: for await response in api.messages() {
    switch response {
    case .contractDetails(_, let contract, let details):
        print(contract.conID, details.longName)
    case .contractDetailsEnd:
        break messageLoop
    case .error(_, let code, let message):
        print(code, message)
        break messageLoop
    default:
        break
    }
}

try await api.disconnect()
```

The first argument of ``Connection/init(id:with:)`` is the API client id. Every simultaneous connection to the same
gateway needs its own.

## Default ports

| Application | Live | Paper |
| --- | --- | --- |
| IB Gateway | 4001 | 4002 |
| Trader Workstation | 7496 | 7497 |

``Connection/Configuration/live(_:)`` and ``Connection/Configuration/simulated(_:)`` pick the port for you.

## Where to go next

- <doc:Connecting> for configuration, reconnecting and link status.
- <doc:RequestsAndResponses> for how requests, ids and the response stream fit together.
- <doc:MarketData>, <doc:HistoricalBars> and <doc:PlacingOrders> for the common tasks.
