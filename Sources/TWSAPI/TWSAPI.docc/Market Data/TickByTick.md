# Tick-by-tick data

Every trade or quote change, as it happens.

## Overview

Market data from <doc:MarketData> is a sampled snapshot taken several times per second. Tick-by-tick data is the
Time & Sales feed and delivers each tick. Use `IBPBTickByTickRequest` with a ``TickByTickType``:

```swift
var request = IBPBTickByTickRequest()
request.reqID = 40
request.contract = contract
request.tickType = TickByTickType.Last.rawValue
request.numberOfTicks = 0       // non-zero first sends that many historical ticks (max 1000)
request.ignoreSize = false      // for BidAsk: skip updates that only change size
try await api.sendRequest(request)

for await response in api.messages() {
    switch response {
    case .tickByTickLast(let id, let tick) where id == request.reqID:
        print(tick.time, tick.price, tick.size, tick.exchange)
    case .tickByTickBidAsk(let id, let tick) where id == request.reqID:
        print(tick.priceBid, tick.sizeBid, tick.priceAsk, tick.sizeAsk)
    case .tickByTickMid(let id, let tick) where id == request.reqID:
        print(tick.price)
    default:
        break
    }
}
```

| ``TickByTickType`` | Response | Payload |
| --- | --- | --- |
| `Last` | `tickByTickLast` | `IBPBHistoricalTickLast` |
| `AllLast` | `tickByTickLast` | `IBPBHistoricalTickLast` |
| `BidAsk` | `tickByTickBidAsk` | `IBPBHistoricalTickBidAsk` |
| `MidPoint` | `tickByTickMid` | `IBPBHistoricalTick` |

The payloads are the same types used for <doc:HistoricalTicks>, so live and historical ticks are handled alike.
`AllLast` also includes trade types left out of `Last`, such as combos, derivatives and average-price trades.

### Restrictions

- Not available for options or combos. Index data is limited to CME indexes.
- Needs a Level 1 market data subscription.
- One request per instrument within 15 seconds.
- Simultaneous subscriptions are capped at 5% of your market data lines.
- A tick with zero price and zero size and the *past limit* attribute set is a halt. A zero tick right after it
  is the resumption.

### Cancel

```swift
var cancel = IBPBCancelTickByTick()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

## Topics

- <doc:MarketData>
- <doc:HistoricalTicks>
- ``TickByTickType``
