# Wall Street Horizon

Corporate event calendar data.

## Overview

Wall Street Horizon (WSH) data needs the WSH subscription on your account. Fetch the metadata first, then request
events. Both answers arrive as JSON in a `Data` value, and `JSONDecoder` or `JSONSerialization` read it.

### Metadata

`IBPBWshMetaDataRequest` returns the filters and event types available to you:

```swift
var request = IBPBWshMetaDataRequest()
request.reqID = 140
try await api.sendRequest(request)

for await response in api.messages() {
    if case .wshMetaData(let id, let json) = response, id == request.reqID {
        print(String(decoding: json, as: UTF8.self))
        break
    }
}
```

Cancel with `IBPBCancelWshMetaData`.

### Events

`IBPBWshEventDataRequest` returns events for a contract, or for filter sets:

```swift
var request = IBPBWshEventDataRequest()
request.reqID = 141
request.conID = 265598
request.fillWatchlist = false
request.fillPortfolio = false
request.fillCompetitors = false
request.startDate = "20260101"
request.endDate = "20260331"
request.totalLimit = 50
try await api.sendRequest(request)

for await response in api.messages() {
    if case .wshEventData(let id, let json) = response, id == request.reqID {
        print(String(decoding: json, as: UTF8.self))
        break
    }
}
```

Use `conID` to ask about one contract, or set `fillWatchlist`, `fillPortfolio` and `fillCompetitors` to expand
the request to those sets. The `filter` field takes a JSON string built from the metadata. Cancel with
`IBPBCancelWshEventData`.

## Topics

- <doc:ContractDetails>
