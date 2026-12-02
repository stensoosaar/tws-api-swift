# Market depth

Level II order book data.

## Overview

`IBPBMarketDepthRequest` subscribes to the order book of a contract. Each change arrives as
``Response/marketDepth(requestID:payload:)``.

```swift
var request = IBPBMarketDepthRequest()
request.reqID = 30
request.contract = contract
request.numRows = 10
request.isSmartDepth = false
try await api.sendRequest(request)

for await response in api.messages() {
    if case .marketDepth(let id, let row) = response, id == request.reqID {
        let side = row.side == 1 ? "bid" : "ask"
        switch row.operation {
        case 0: print("insert", side, row.position, row.price, row.size)
        case 1: print("update", side, row.position, row.price, row.size)
        case 2: print("delete", side, row.position)
        default: break
        }
    }
}
```

`IBPBMarketDepthData` fields:

| Field | Meaning |
| --- | --- |
| `position` | The row of the book being changed. |
| `operation` | `0` insert, `1` update, `2` delete. |
| `side` | `0` ask, `1` bid. |
| `price`, `size` | The level. `size` is a decimal string. |
| `marketMaker` | Market maker or exchange of the level. |
| `isSmartDepth` | The row comes from SMART depth, which aggregates exchanges. |

Keep your own array per side and apply operations in order.

### Smart depth

With `isSmartDepth = true`, depth is aggregated from several exchanges. ``Response/marketDepthExchanges(_:)`` and
`IBPBMarketDepthExchangesRequest` list the exchanges that offer depth, and `IBPBSmartComponentsRequest` lists the
SMART components (answers to that one are not decoded yet, see <doc:TWSAPI#Unsupported-Features>).

### Limits and cancelling

Depth needs a Level II subscription. Only three distinct depth requests may be open at once (error 309), though
the same instrument can be requested more than once.

```swift
var cancel = IBPBCancelMarketDepth()
cancel.reqID = request.reqID
cancel.isSmartDepth = false
try await api.sendRequest(cancel)
```

## Topics

- <doc:MarketData>
- <doc:PacingAndLimits>
