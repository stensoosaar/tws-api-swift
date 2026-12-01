# Scanners

Market scans that match the TWS Advanced Market Scanner.

## Overview

A scanner returns a ranked list of contracts for a scan code, instrument and location. If you cannot build a
scan in the TWS Advanced Market Scanner, the API cannot either.

### Valid parameters

`IBPBScannerParametersRequest` has no `reqID`. The answer is XML that lists every valid instrument, location,
scan code and filter:

```swift
try await api.sendRequest(IBPBScannerParametersRequest())

for await response in api.messages() {
    if case .scannerParameters(let xml) = response {
        print(String(decoding: xml, as: UTF8.self).count, "bytes of XML")
        break
    }
}
```

The XML is large. Take the codes for `instrument`, `locationCode`, `scanCode` and filters from it.

### Subscribe

```swift
var scan = IBPBScannerSubscription()
scan.numberOfRows = 20
scan.instrument = "STK"
scan.locationCode = "STK.US.MAJOR"
scan.scanCode = "TOP_PERC_GAIN"
scan.abovePrice = 5
scan.aboveVolume = 100_000

var request = IBPBScannerSubscriptionRequest()
request.reqID = 110
request.scannerSubscription = scan
try await api.sendRequest(request)

for await response in api.messages() {
    if case .scannerData(let id, let rows) = response, id == request.reqID {
        for row in rows {
            print(row.rank, row.contract.symbol, row.contract.conID)
        }
    }
}
```

Each ``Response/scannerData(requestID:payload:)`` is a list of `IBPBScannerDataElement` with the `rank` and a
partly filled `contract`. Resolve it with <doc:ContractDetails> before trading.

Generic filters go in `scannerSubscriptionFilterOptions` as tag/value pairs, for example
`["usdMarketCapAbove": "10000"]`. Leave `scannerSubscriptionOptions` empty.

### Limits and cancelling

A scan returns at most 50 results, and only 10 scanners can be active at once. The subscription keeps sending
periodic updates until cancelled:

```swift
var cancel = IBPBCancelScannerSubscription()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

## Topics

- <doc:ContractDetails>
