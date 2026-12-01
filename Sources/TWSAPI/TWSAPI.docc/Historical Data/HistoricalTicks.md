# Historical ticks

Historical Time & Sales: every trade or quote change for a past period.

## Overview

`IBPBHistoricalTicksRequest` returns the same data as the TWS Time & Sales window. Set exactly one of
`startDateTime` and `endDateTime`, plus `numberOfTicks` (at most 1000).

```swift
var request = IBPBHistoricalTicksRequest()
request.reqID = 100
request.contract = contract
request.startDateTime = "20260105 09:30:00"   // in the TWS login time zone
request.numberOfTicks = 500
request.whatToShow = "TRADES"                 // TRADES, BID_ASK or MIDPOINT
request.useRth = true
request.ignoreSize = false
try await api.sendRequest(request)

loop: for await response in api.messages() {
    switch response {
    case .historicalTicksLast(let id, let ticks, let done) where id == request.reqID:
        ticks.forEach { print($0.time, $0.price, $0.size, $0.exchange) }
        if done { break loop }
    default:
        break
    }
}
```

The response case follows `whatToShow`:

| `whatToShow` | Response | Payload |
| --- | --- | --- |
| `TRADES` | `historicalTicksLast` | `IBPBHistoricalTickLast` |
| `BID_ASK` | `historicalTicksBidAsk` | `IBPBHistoricalTickBidAsk` |
| `MIDPOINT` | `historicalTicks` | `IBPBHistoricalTick` |

Each carries a `done` flag that is `true` on the final batch. The payload types are shared with <doc:TickByTick>.

### Restrictions

- Only the last three years are available. Combos are not supported.
- A request cannot span trading sessions. Make one request per session.
- To complete a full second, more ticks than requested may be returned.
- Needs a Level 1 market data subscription.

Cancel with `IBPBCancelHistoricalTicks`.

## Topics

- <doc:TickByTick>
- <doc:HistoricalBars>
