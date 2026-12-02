# Requests and responses

How to build a request, match its answers, and cancel it.

## Requests are structs

Each operation is a value type that conforms to ``Request``. Fill in the fields, then send it:

```swift
var request = IBPBMarketDataRequest()
request.reqID = 7
request.contract = contract
try await api.sendRequest(request)
```

Three protocols describe them:

- ``Request``: anything that can be sent. It knows its ``RequestType``.
- ``UserRequest``: a request that carries a `reqID` you choose.
- ``CancellableRequest``: a request that can produce its own cancel request via `cancel`.

Because requests are plain values you can store them, compare them (`Equatable`), and look them up when the answer
arrives. A dictionary keyed by `reqID` is the usual way:

```swift
var pending: [Int32: any Request] = [:]
pending[request.reqID] = request
```

Optional protobuf fields follow the generated API: assigning a value sets it, `clearX()` unsets it, and `hasX`
tells you whether it is set. Quantities that can be fractional, such as `totalQuantity` and `position`, are
decimal `String`s.

## Responses are one stream

``Connection/messages()`` yields ``Response`` values. Each case carries the `reqID` it answers, so match it
against the request you are tracking:

```swift
for await response in api.messages() {
    switch response {
    case .marketData(let id, let tick) where id == request.reqID:
        print(tick)
    case .error(let id, let code, let message):
        print("request \(id): \(code) \(message)")
    default:
        break
    }
}
```

The cases are grouped as in the official reference:

| Area | Cases |
| --- | --- |
| Account and positions | `managedAccounts`, `accountUpdate`, `accountUpdateEnd`, `accountPNL`, `positionSize`, `positionSizeEnd`, `positionPNL`, `accountUpdateTime` |
| Contracts | `contractDetails`, `contractDetailsEnd`, `matchingSymbols`, `optionDetails`, `optionDetailsEnd`, `scannerParameters`, `scannerData` |
| Market data | `marketData`, `marketDataType`, `tickParameters`, `tickSnapshotEnd`, `marketDepth`, `barUpdate`, `tickByTick…`, `rerouteMarketData`, `marketRule` |
| Historical data | `historicBars`, `historicalBarUpdate`, `historicalBarsEnd`, `headTimestamp`, `histogram`, `historicalTicks…` |
| Orders | `openOrder`, `openOrderEnd`, `executionUpdate`, `execution`, `executionEnd`, `completedOrder`, `completedOrderEnd`, `orderBound`, `commissionReport` |
| Events | `wshMetaData`, `wshEventData` |
| System | `currentTime`, `currentTimeInMS`, `newsBulletins`, `error`, `status` |

`Response.nextOrderID` exists but is consumed by ``Connection`` and never reaches your stream. Use
``Connection/nextOrderID()``.

## Two kinds of ids

| Id | Used for | Rule |
| --- | --- | --- |
| `reqID` | Market data, contract details, historical data, account and PnL requests | Chosen by you. May repeat once the previous request with that id is finished. |
| Order id | Placing, modifying and cancelling orders | Strictly increasing. Get it from ``Connection/nextOrderID()``. |

``Connection/nextOrderID()`` hands out the next id from the gateway's counter and increments it. It is safe to
use it for generic `reqID`s too, but you do not have to.

## Snapshot, then stream

Many subscriptions first send the current state as a burst, followed by an *end* case (`contractDetailsEnd`,
`openOrderEnd`, `positionSizeEnd`, `executionEnd`, `historicalBarsEnd` and so on). Some then keep streaming
updates. Treat the end marker as the point where your initial state is complete.

## Cancelling

Streaming subscriptions stay open on the gateway until you cancel them. Stopping your loop or cancelling your
`Task` does not.

```swift
var cancel = IBPBCancelMarketData()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

Every subscription type has a matching `IBPBCancel…` request. A cancelled `reqID` can be reused afterwards.

## Topics

- ``Request``
- ``UserRequest``
- ``CancellableRequest``
- ``Response``
- ``RequestType``
