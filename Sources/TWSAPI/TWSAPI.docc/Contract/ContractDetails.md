# Contract details

Resolving a contract and reading its trading rules.

## Overview

Send an `IBPBContractDataRequest`. The gateway answers with one ``Response/contractDetails(requestID:contract:details:)``
per match, then ``Response/contractDetailsEnd(requestID:)``.

```swift
var request = IBPBContractDataRequest()
request.reqID = 1
request.contract = query
try await api.sendRequest(request)

var matches: [IBPBContract] = []
loop: for await response in api.messages() {
    switch response {
    case .contractDetails(let id, let contract, let details) where id == request.reqID:
        matches.append(contract)
        print(details.longName, details.minTick, details.validExchanges)
    case .contractDetailsEnd(let id) where id == request.reqID:
        break loop
    case .error(let id, let code, let message) where id == request.reqID:
        print(code, message)
        break loop
    default:
        break
    }
}
```

The contract in each answer is the resolved, pointer-form `IBPBContract`.

### What details contain

`IBPBContractDetails` carries the instrument's trading rules and descriptive data. Commonly used fields:

| Field | Meaning |
| --- | --- |
| `longName`, `industry`, `category`, `subcategory` | Descriptive data. |
| `minTick`, `marketRuleIds` | Price increment, and the market rules that define it per exchange. See <doc:MarketRules>. |
| `orderTypes`, `validExchanges` | Order types and exchanges supported. |
| `timeZoneID`, `tradingHours`, `liquidHours` | Session schedule. |
| `underConID`, `underSymbol`, `underSecType` | The underlying, for derivatives. |
| `realExpirationDate`, `contractMonth` | Expiry details. |
| `minSize`, `sizeIncrement`, `suggestedSizeIncrement` | Size rules, including fractional trading. |

Bond lookups answer with the same case. Bond-specific fields are on the details value.

### Cancelling

A lookup that can return many matches can be stopped with `IBPBCancelContractData` and the same `reqID`.

### Tips

- Look contracts up once at session start and keep the results.
- Expect several results for loose queries, such as a symbol listed on more than one exchange.

## Topics

- <doc:Contracts>
- <doc:SymbolSearch>
- <doc:MarketRules>
