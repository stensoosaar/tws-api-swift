# Modifying and cancelling orders

Changing a working order, cancelling one, or cancelling everything.

## Modify

Resend `IBPBPlaceOrderRequest` with the **same order id** and the changed fields. Send the complete order, not
just the changes, and keep the contract the same. Fields such as quantity, prices and time in force can be
changed; the instrument cannot.

```swift
var modified = original            // the IBPBOrder you placed
modified.lmtPrice = 150.50

var request = IBPBPlaceOrderRequest()
request.orderID = orderID          // same id as before
request.contract = contract
request.order = modified
try await api.sendRequest(request)
```

## Cancel one order

```swift
var cancel = IBPBCancelOrderRequest()
cancel.orderID = orderID
try await api.sendRequest(cancel)
```

`IBPBCancelOrderRequest` also takes an `orderCancel` (`IBPBOrderCancel`) for the manual cancel time and external
operator fields used in some regulated setups. Leave it unset otherwise.

The order moves to `PendingCancel` and then `Cancelled`, reported through ``Response/executionUpdate(_:)``. Error 202
is the cancellation notice. You can only cancel orders your client can see; see the master client note in
<doc:Connecting>.

## Cancel everything

```swift
try await api.sendRequest(IBPBGlobalCancelRequest())
```

`IBPBGlobalCancelRequest` cancels every open order for the account, including orders placed from TWS and other
clients.

## Topics

- <doc:PlacingOrders>
- <doc:OrderStatusAndExecutions>
