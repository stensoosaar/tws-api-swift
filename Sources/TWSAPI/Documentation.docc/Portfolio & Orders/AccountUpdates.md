# Account updates

Streaming account values for one or more accounts and models.

## Overview

`IBPBAccountUpdatesMultiRequest` subscribes to the values shown in the TWS Account window. It works for any
account structure, for several accounts at once, and for model portfolios. The library supports this multi-account
form; the single-account `IBPBAccountDataRequest` and account summary requests are not decoded yet
(see <doc:TWSAPI#Unsupported-Features>).

### Find the accounts

The accounts you can see are known right after connecting:

```swift
print(api.managedAccounts)
```

The same list arrives in the stream as ``Response/managedAccounts(_:)``. It is also what the gateway reports for
the official `reqManagedAccts`.

### Subscribe

```swift
var request = IBPBAccountUpdatesMultiRequest()
request.reqID = 10
request.account = "U1234567"
request.modelCode = ""          // empty for the account itself, or a model code
request.ledgerAndNlv = true     // also report per-currency ledger values and net liquidation
try await api.sendRequest(request)

var values: [String: String] = [:]
loop: for await response in api.messages() {
    switch response {
    case .accountUpdate(let id, let update) where id == request.reqID:
        values[update.key + "/" + update.currency] = update.value
    case .accountUpdateEnd(let id) where id == request.reqID:
        print("initial snapshot complete: \(values.count) values")
        // updates keep arriving after this point
    case .accountUpdateTime(let time):
        print("account updated at", time)
    default:
        break
    }
}
```

The gateway sends the full current state, then ``Response/accountUpdateEnd(requestID:)``, then individual changes as
they happen. Keep a dictionary of the latest value per key and update it as messages arrive.

### Values

Each `IBPBAccountUpdateMulti` has `account`, `modelCode`, `key`, `value` and `currency`. All values are strings.
Common keys include:

| Key | Meaning |
| --- | --- |
| `NetLiquidation` | Total account value. |
| `TotalCashValue`, `AvailableFunds`, `BuyingPower` | Cash and what you can still use. |
| `EquityWithLoanValue`, `ExcessLiquidity`, `Cushion` | Margin health. |
| `InitMarginReq`, `MaintMarginReq` | Margin requirements. |
| `UnrealizedPnL`, `RealizedPnL` | Profit and loss. |
| `GrossPositionValue` | Value of open positions. |

The official reference lists the complete set of keys and their meanings.

### Cancel

```swift
var cancel = IBPBCancelAccountUpdatesMulti()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

## Topics

- <doc:Positions>
- <doc:ProfitAndLoss>
