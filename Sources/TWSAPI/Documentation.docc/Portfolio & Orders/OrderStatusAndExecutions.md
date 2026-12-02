# Order status and executions

Following orders, fills and commissions.

## Status updates

Every order you place produces a stream of messages:

| Response | Meaning |
| --- | --- |
| ``Response/openOrder(orderID:contract:order:state:)`` | The order's current definition and `IBPBOrderState`, with margin and commission data. |
| ``Response/executionUpdate(_:)`` | An `IBPBOrderStatus` change: the official `orderStatus` callback. |
| ``Response/execution(requestID:contract:execution:)`` | A fill (`IBPBExecution`). |
| ``Response/commissionReport(_:)`` | Commission and realised P&L for an `execID`. |
| ``Response/orderBound(permID:clientID:orderID:)`` | A permanent id was bound to an API order id. |

```swift
for await response in api.messages() {
    switch response {
    case .executionUpdate(let status):
        print(status.orderID, status.status, status.filled, status.remaining, status.avgFillPrice)
    case .execution(_, let contract, let fill):
        print(contract.symbol, fill.side, fill.shares, fill.price, fill.execID)
    case .commissionReport(let report):
        print(report.execID, report.commissionAndFees, report.realizedPnl)
    default:
        break
    }
}
```

`IBPBOrderStatus` has `orderID`, `status`, `filled`, `remaining`, `avgFillPrice`, `lastFillPrice`, `permID`,
`parentID`, `clientID`, `whyHeld` and `mktCapPrice`. `status` matches ``OrderStatus``: `PendingSubmit`,
`PreSubmitted`, `Submitted`, `Filled`, `PendingCancel`, `Cancelled`, `Inactive`, `ApiPending` and `ApiCancelled`.

Status messages can repeat, and a fill can be reported by both a status change and an `execution`. Use `execID`
to deduplicate executions. Fills and their commission reports arrive separately, joined by `execID`.

## Open orders

```swift
try await api.sendRequest(IBPBOpenOrdersRequest())       // orders of this client
try await api.sendRequest(IBPBAllOpenOrdersRequest())    // orders of all clients
```

Either answers with an `openOrder` per order, then ``Response/openOrderEnd``. Only orders from this client's id are
returned unless you are the master client; see <doc:Connecting>.

`IBPBAutoOpenOrdersRequest` asks TWS to send new TWS orders automatically. Use it with client id `0`.

## Completed orders

```swift
var request = IBPBCompletedOrdersRequest()
request.apiOnly = false
try await api.sendRequest(request)
```

Completed orders arrive as ``Response/completedOrder(contract:order:state:)`` followed by
``Response/completedOrderEnd``.

## Executions

`IBPBExecutionRequest` returns executions that match a filter. Without a filter you get the current day's:

```swift
var filter = IBPBExecutionFilter()
filter.acctCode = "U1234567"
filter.symbol = "AAPL"
filter.secType = "STK"
filter.lastNdays = 1

var request = IBPBExecutionRequest()
request.reqID = 130
request.executionFilter = filter
try await api.sendRequest(request)

loop: for await response in api.messages() {
    switch response {
    case .execution(let id, let contract, let fill) where id == request.reqID:
        print(contract.symbol, fill.time, fill.shares, fill.price)
    case .executionEnd(let id) where id == request.reqID:
        break loop
    default:
        break
    }
}
```

The filter can limit by client id, account, time, symbol, security type, exchange and side. Executions are kept
for the current day through the API, and the master client sees every client's.

## Topics

- <doc:PlacingOrders>
- <doc:ModifyingAndCancellingOrders>
- ``OrderStatus``
