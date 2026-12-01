# Earliest data point

Finding where the available history of a contract begins.

## Overview

`IBPBHeadTimestampRequest` returns the timestamp of the first data point for a contract and data type. Use it to
choose the start of a <doc:HistoricalBars> or <doc:HistoricalTicks> series.

```swift
var request = IBPBHeadTimestampRequest()
request.reqID = 80
request.contract = contract
request.whatToShow = BarSource.trades.rawValue // or simply "TRADES"
request.useRth = true
request.formatDate = 1
try await api.sendRequest(request)

for await response in api.messages() {
    if case .headTimestamp(let id, let date) = response, id == request.reqID {
        print("history starts", date)
        break
    }
}
```

`formatDate` `1` returns a UTC `yyyyMMdd-HH:mm:ss` string and `2` returns epoch time. The date arrives as a string.

A head timestamp request counts as an ongoing historical request. Always cancel it, and note that it follows the
small-bar pacing rules whatever bar size you intend to request next.

```swift
var cancel = IBPBCancelHeadTimestamp()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

## Topics

- <doc:HistoricalBars>
- <doc:PacingAndLimits>
