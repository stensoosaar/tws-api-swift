# Profit and loss

Real-time daily, unrealized and realized P&L for accounts and single positions.

## Account P&L

```swift
var request = IBPBPnLRequest()
request.reqID = 12
request.account = "U1234567"
request.modelCode = ""
try await api.sendRequest(request)

for await response in api.messages() {
    if case .accountPNL(let id, let pnl) = response, id == request.reqID {
        print(pnl.dailyPnL, pnl.unrealizedPnL, pnl.realizedPnL)
    }
}
```

``Response/accountPNL(requestID:payload:)`` carries `dailyPnL`, `unrealizedPnL` and `realizedPnL`, and it does not
repeat the account. Keep the request in a dictionary keyed by `reqID` to know which account an update belongs to.
Updates arrive approximately once per second.

Cancel with `IBPBCancelPnL`.

## Single-position P&L

Subscribe per contract with `IBPBPnLSingleRequest`, using the contract id:

```swift
var request = IBPBPnLSingleRequest()
request.reqID = 13
request.account = "U1234567"
request.conID = 265598
try await api.sendRequest(request)

for await response in api.messages() {
    if case .positionPNL(let id, let pnl) = response, id == request.reqID {
        print(pnl.position, pnl.dailyPnL, pnl.unrealizedPnL, pnl.realizedPnL, pnl.value)
    }
}
```

`IBPBPnLSingle` adds `position` and the current position `value`. Cancel with `IBPBCancelPnLSingle`.

## Topics

- <doc:AccountUpdates>
- <doc:Positions>
