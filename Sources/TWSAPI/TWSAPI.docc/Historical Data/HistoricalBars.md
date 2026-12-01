# Historical bars

OHLCV bar series, optionally kept up to date with live updates.

## Overview

`IBPBHistoricalDataRequest` returns bars for a window of time. The library replaces the official `endDateTime` and
`duration` strings with a single `dateInterval`:

```swift
var request = IBPBHistoricalDataRequest()
request.reqID = 70
request.contract = contract
request.dateInterval = DateInterval.lookback(1, unit: .month)
request.barSizeSetting = BarSize.hour1.rawValue
request.whatToShow = BarSource.trades.rawValue
request.useRth = true
try await api.sendRequest(request)

loop: for await response in api.messages() {
    switch response {
    case .historicBars(let id, let bars) where id == request.reqID:
        for bar in bars {
            print(bar.date, bar.high, bar.low, bar.close, bar.volume)
        }
    case .historicalBarsEnd(let id) where id == request.reqID:
        break loop
    case .error(let id, let code, let message) where id == request.reqID:
        print(code, message)
        break loop
    default:
        break
    }
}
```

### Date interval

`DateInterval.lookback(_:unit:until:)` builds a window that looks back from now or from a given end
date. Setting `dateInterval` fills in `endDateTime` and `duration` for you:

- An interval that ends in the past is a fixed window. The end time is written in your current time zone.
- An interval that ends in the future leaves the end empty and sets `keepUpToDate`, which turns on live updates
  (see below).

You can still set `endDateTime`, `duration` and `keepUpToDate` directly if you prefer the official fields.

### Bar sizes and data type

Use ``BarSize`` for `barSizeSetting` (`"1 secs"` through `"1 month"`) and ``BarSource`` for `whatToShow`:
`TRADES`, `MIDPOINT`, `BID`, `ASK`, `BID_ASK`, `ADJUSTED_LAST`, `HISTORICAL_VOLATILITY`,
`OPTION_IMPLIED_VOLATILITY`, yield types, `SCHEDULE` and `AGGTRADES`.

For forex, indexes and CFDs use `midPoint`, since they have no centralised trade tape. Pick the window and bar size
together so one request returns a few thousand bars, not tens of thousands.

`useRth` limits bars to regular trading hours. `formatDate` selects how `bar.date` is written, as a formatted
date string or as epoch time. Day bars always use `yyyyMMdd`.

### Live updates

An open-ended interval keeps the request alive after the initial bars. Updates to the current bar arrive as
``Response/historicalBarUpdate(requestID:payload:)``.

```swift
request.dateInterval = DateInterval.lookback(1, unit: .day, until: .distantFuture)
...
case .historicalBarUpdate(let id, let bar) where id == request.reqID:
    print("current bar", bar.close)
```

### Cancel

Streaming requests stay open until cancelled:

```swift
var cancel = IBPBCancelHistoricalData()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

### Limits

Historical requests are paced and some data does not exist. Read <doc:PacingAndLimits> before requesting small bars
or many contracts.

## Topics

- <doc:HeadTimestamp>
- <doc:Histograms>
- <doc:HistoricalTicks>
- <doc:RealTimeBars>
- ``BarSize``
- ``BarSource``
