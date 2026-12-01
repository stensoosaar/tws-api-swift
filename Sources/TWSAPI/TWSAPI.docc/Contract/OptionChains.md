# Option chains

Listing the expirations and strikes available for an underlying.

## Overview

Requesting contract details for every option of an underlying is slow. `IBPBSecDefOptParamsRequest` returns the
expirations and strikes per exchange in one call.

```swift
var request = IBPBSecDefOptParamsRequest()
request.reqID = 3
request.underlyingSymbol = "AAPL"
request.underlyingSecType = "STK"
request.underlyingConID = 265598
request.futFopExchange = ""          // empty for stock options
try await api.sendRequest(request)

loop: for await response in api.messages() {
    switch response {
    case .optionDetails(let id, let chain) where id == request.reqID:
        print(chain.exchange, chain.tradingClass, chain.multiplier)
        print(chain.expirations.count, "expirations,", chain.strikes.count, "strikes")
    case .optionDetailsEnd(let id) where id == request.reqID:
        break loop
    default:
        break
    }
}
```

One ``Response/optionDetails(requestID:details:)`` arrives per exchange and trading class. The `expirations` and
`strikes` lists are not paired: not every strike exists for every expiry. To trade one, build an option contract
from a listed expiry and strike (see <doc:Contracts>), then confirm it with <doc:ContractDetails>.

For futures options, set `futFopExchange` to the exchange and `underlyingSecType` to `"FUT"`.

## Topics

- <doc:Contracts>
- <doc:ContractDetails>
- <doc:OptionsAndGreeks>
