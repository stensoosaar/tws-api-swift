# Histograms

Distribution of trading activity by price level.

## Overview

Where historical bars give data over time, `IBPBHistogramDataRequest` gives it by price. The `timePeriod` is a
duration string such as `"3 days"` or `"1 week"`, using the same strings as historical bar sizes.

```swift
var request = IBPBHistogramDataRequest()
request.reqID = 90
request.contract = contract
request.useRth = true
request.timePeriod = "3 days"
try await api.sendRequest(request)

for await response in api.messages() {
    if case .histogram(let id, let entries) = response, id == request.reqID {
        for entry in entries {
            print(entry.price, entry.size)
        }
        break
    }
}
```

The answer is a single ``Response/histogram(requestID:payload:)`` with one `IBPBHistogramDataEntry` (price and
size) per price level. Cancel an open request with `IBPBCancelHistogramData`.

## Topics

- <doc:HistoricalBars>
