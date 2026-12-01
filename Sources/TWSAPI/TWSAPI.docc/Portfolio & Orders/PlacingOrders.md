# Placing orders

Building an order and sending it with `IBPBPlaceOrderRequest`.

## Overview

An order is an `IBPBContract` plus an `IBPBOrder`, sent with an order id from ``Connection/nextOrderID()``.
Order ids must be strictly increasing, and the connection guarantees that, including across reconnects.

```swift
var order = IBPBOrder()
order.action = Action.buy.rawValue
order.orderType = OrderType.limit.rawValue
order.totalQuantity = "100"
order.lmtPrice = 150.25
order.tif = TimeInForce.day.rawValue
order.transmit = true

var request = IBPBPlaceOrderRequest()
request.orderID = try await api.nextOrderID()
request.contract = contract            // a resolved contract, see ContractDetails
request.order = order
try await api.sendRequest(request)
```

The typed enums ``Action``, ``OrderType`` and ``TimeInForce`` provide the raw strings the gateway expects. The
`IBPBOrder` fields mirror the official `Order` class, and quantities are decimal strings so fractional shares work.

After sending, the order reports back through <doc:OrderStatusAndExecutions>: an `openOrder`, then
`executionUpdate` status changes, then `execution` and `commissionReport` for fills. Errors for the order arrive as
``Response/error(requestID:code:message:)`` with the order id as `requestID`.

### Common fields

| Field | Meaning |
| --- | --- |
| `action` | `BUY`, `SELL` or `SSHORT`. |
| `orderType` | `MKT`, `LMT`, `STP`, `STP LMT`, `TRAIL`, `MOC`, `LOC`, `REL`, … see ``OrderType``. |
| `totalQuantity` | Quantity as a decimal string. |
| `lmtPrice`, `auxPrice` | Limit price, and stop or offset price depending on the order type. |
| `tif` | Time in force: `DAY`, `GTC`, `IOC`, `GTD`, `OPG`, `FOK`, … |
| `goodTillDate`, `goodAfterTime` | For `GTD` and scheduled orders. |
| `outsideRth` | Allow fills outside regular trading hours. |
| `account` | Account to trade in, needed with several accounts. |
| `orderRef` | Your own label, echoed on executions. |
| `transmit` | `false` holds the order in TWS without sending it, used to build bracket orders. |
| `parentID`, `ocaGroup`, `ocaType` | Parent-child links and one-cancels-all groups. |
| `algoStrategy`, `algoParams` | IB algos, see ``AlgoStrategy``. |
| `conditions` | Order conditions such as price or time triggers. |
| `whatIf` | Do not place; return margin and commission impact. |

Prices must respect the instrument's tick size. See <doc:MarketRules>.

### Bracket orders

A bracket is a parent plus attached profit and stop orders. Give each child the parent's order id as `parentID`,
and set `transmit` to `false` on every order except the last one, which transmits the whole group:

```swift
let parentID = try await api.nextOrderID()

var parent = IBPBOrder()
parent.action = "BUY"; parent.orderType = "LMT"; parent.totalQuantity = "100"
parent.lmtPrice = 150; parent.transmit = false

var profit = IBPBOrder()
profit.action = "SELL"; profit.orderType = "LMT"; profit.totalQuantity = "100"
profit.lmtPrice = 160; profit.parentID = parentID; profit.transmit = false

var stop = IBPBOrder()
stop.action = "SELL"; stop.orderType = "STP"; stop.totalQuantity = "100"
stop.auxPrice = 145; stop.parentID = parentID; stop.transmit = true

for (id, order) in [(parentID, parent), (parentID + 1, profit), (parentID + 2, stop)] {
    var request = IBPBPlaceOrderRequest()
    request.orderID = id
    request.contract = contract
    request.order = order
    try await api.sendRequest(request)
}
```

Reserve the ids first: the children use the ids that follow the parent's, so take them with `nextOrderID()` twice
more instead of adding to the parent id when other tasks may also be placing orders.

### Test an order's impact

Set `whatIf = true` and the gateway returns the order's margin and commission impact without placing it. The
result is an ``Response/openOrder(orderID:contract:order:state:)`` whose `state` has the before, change and after
values for initial margin, maintenance margin and equity with loan, plus the commission and fees.

```swift
order.whatIf = true
...
case .openOrder(let id, _, _, let state) where id == request.orderID:
    print(state.initMarginChange, state.maintMarginChange, state.commissionAndFees)
```

## Topics

- <doc:ModifyingAndCancellingOrders>
- <doc:OrderStatusAndExecutions>
- <doc:MarketRules>
- ``Action``
- ``OrderType``
- ``TimeInForce``
