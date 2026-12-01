# Real-time bars

Five-second OHLCV bars streamed live.

## Overview

`IBPBRealTimeBarsRequest` streams one bar every five seconds. Five seconds is the only bar size the gateway
supports; the `barSize` field is ignored. For longer bars, aggregate them yourself or use <doc:HistoricalBars> with updates.

```swift
var request = IBPBRealTimeBarsRequest()
request.reqID = 50
request.contract = contract
request.barSize = 5
request.whatToShow = WhatToShow.TRADES.rawValue
request.useRth = true
try await api.sendRequest(request)

for await response in api.messages() {
    if case .barUpdate(let id, let bar) = response, id == request.reqID {
        print(bar.time, bar.high, bar.low, bar.close, bar.volume, bar.wap, bar.count)
    }
}
```

`whatToShow` can be `TRADES`, `MIDPOINT`, `BID` or `ASK`. `useRth` restricts bars to regular trading hours.
`IBPBRealTimeBarTick` has the bar's start `time` as Unix seconds, `high`, `low`, `close`, `volume`, `wap` and
`count`.

Bars keep arriving for as long as the subscription is open. The request follows the same pacing as historical
data, and each subscription also uses a market data line. See <doc:PacingAndLimits>.

Cancel with `IBPBCancelRealTimeBars`.

## Topics

- <doc:HistoricalBars>
- <doc:MarketData>
