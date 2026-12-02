# Market data types

Switching between live, frozen and delayed data.

## Overview

By default market data requests ask for live data, which needs a market data subscription. Send
`IBPBMarketDataTypeRequest` *before* subscribing to change what you get:

```swift
var request = IBPBMarketDataTypeRequest()
request.marketDataType = MarketDataType.delayed.rawValue
try await api.sendRequest(request)
```

| ``MarketDataType`` | Id | Meaning |
| --- | --- | --- |
| `realtime` | 1 | Live streaming data. Needs a subscription. |
| `frozen` | 2 | The last data recorded at the close, when no live quote is available. |
| `delayed` | 3 | Free data, 15 to 20 minutes late, delivered as `Delayed…` tick events. |
| `delayedFrozen` | 4 | Delayed data for users without subscriptions. Outside sessions, the previous data. |

The gateway reports the type it is actually using as ``Response/marketDataType(requestID:type:)`` for each
subscription. The most recent data your subscriptions allow is returned whichever type you ask for.

The request has no `reqID` and applies to market data requests made after it. If you are not subscribed, error
354 or 10167 appears and delayed data may follow.

```swift
case .marketData(_, .DelayedLast(let price)):
    print("delayed last", price)
case .marketDataType(let id, let type):
    print(id, MarketDataType(rawValue: type) as Any)
```

## Topics

- <doc:MarketData>
- ``MarketDataType``
