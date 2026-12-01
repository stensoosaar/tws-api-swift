# Symbol search

Finding contracts from part of a symbol or name.

## Overview

`IBPBMatchingSymbolsRequest` takes a pattern, which can be a partial symbol or company name. The gateway answers
with a single ``Response/matchingSymbols(requestID:payload:)`` of up to a few dozen results.

```swift
var request = IBPBMatchingSymbolsRequest()
request.reqID = 2
request.pattern = "IBM"
try await api.sendRequest(request)

for await response in api.messages() {
    if case .matchingSymbols(let id, let descriptions) = response, id == request.reqID {
        for description in descriptions {
            let contract = description.contract
            print(contract.conID, contract.symbol, contract.secType,
                  contract.primaryExch, description.derivativeSecTypes)
        }
        break
    }
}
```

Each `IBPBContractDescription` holds a partly filled contract and `derivativeSecTypes`, the derivative types
(options, warrants, …) available on it. The contract is not fully resolved: request its details next to get
everything. See <doc:ContractDetails>.

## Topics

- <doc:ContractDetails>
- <doc:Contracts>
