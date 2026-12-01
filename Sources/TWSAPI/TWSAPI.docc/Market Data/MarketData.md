# Market data

Streaming top-of-book quotes and trade data.

## Overview

`IBPBMarketDataRequest` subscribes to a contract. Bid, ask, last and volume arrive by default; extra data comes
from generic tick types. Everything arrives as ``Response/marketData(requestID:payload:)`` with a ``TickEvent``.

The official API splits this over `tickPrice`, `tickSize`, `tickString` and `tickGeneric`. Here they are one
``TickEvent`` enum.

```swift
var request = IBPBMarketDataRequest()
request.reqID = 20
request.contract = contract
request.genericTickList = ""       // e.g. "233" for RT volume, "104,106" for volatility
request.snapshot = false
try await api.sendRequest(request)

loop: for await response in api.messages() {
    switch response {
    case .marketData(let id, let tick) where id == request.reqID:
        switch tick {
        case .BidPrice(let price):  print("bid", price)
        case .AskPrice(let price):  print("ask", price)
        case .LastPrice(let price): print("last", price)
        case .Volume(let size):     print("volume", size)
        default: break
        }
    case .tickParameters(_, let parameters):
        print("min tick", parameters.minTick, "BBO exchange", parameters.bboExchange)
    case .error(let id, let code, let message) where id == request.reqID:
        print(code, message)
        break loop
    default:
        break
    }
}
```

### Tick events

``TickEvent`` cases are named after the official tick types. They fall into groups:

- **Prices**: `BidPrice`, `AskPrice`, `LastPrice`, `OpenPrice`, `HighPrice`, `LowPrice`, `ClosePrice`, 13, 26 and
  52-week highs and lows, auction and mark prices, ETF NAV values, and `Delayed…` variants.
- **Sizes**: `BidSize`, `AskSize`, `LastSize`, `Volume`, `AverageVolume`, open interest, option volumes,
  auction volume and imbalance, `ShortableShares`.
- **Strings**: `LastTimestamp`, `LastExchange`, `BidExchange`, `AskExchange`, `RTVolumeTimeSales`, `Dividends`, `News`.
- **Generic**: `OptionImpliedVolatility`, `OptionHistoricalVolatility`, `Shortable`, `Halted`, `TradeCount`,
  `TradeRate`, `VolumeRate`, `IndexFuturePremium`, IPO prices.

Sizes are doubles and can be fractional. `Delayed…` cases arrive when you are receiving delayed data; see
<doc:MarketDataTypes>.

### Generic tick lists

`genericTickList` is a comma-separated string of tick ids that adds data beyond the defaults, for example `233`
(RT volume), `236` (shortable), `165` (misc stats), `292` (news). Leave it empty for the default quote.

### Snapshots

Set `snapshot = true` to receive the current values once. The stream ends with
``Response/tickSnapshotEnd(requestID:)``. A snapshot cannot be combined with a generic tick list. A snapshot returns the most recent data from the last 11 seconds, and not every tick type is guaranteed. Regulatory
snapshots (`regulatorySnapshot`, US stocks and options, not on paper accounts) cost 0.01 USD each.

### Cancel

```swift
var cancel = IBPBCancelMarketData()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

An open subscription keeps using a market data line until cancelled. See <doc:PacingAndLimits>.

### Rerouting

If the gateway reroutes a request to a different contract, you receive
``Response/rerouteMarketData(requestID:conid:exchange:)``. Re-request using that contract id and exchange.

## Topics

- <doc:MarketDataTypes>
- <doc:MarketDepth>
- <doc:TickByTick>
- ``TickEvent``
