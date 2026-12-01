# Market rules

Price increments that depend on the price level and exchange.

## Overview

Many instruments have a minimum tick that changes with the price. Contract details list the applicable rule ids
in `marketRuleIds`, one per valid exchange and in the same order as `validExchanges`. Ask for a rule with
`IBPBMarketRuleRequest`:

```swift
var request = IBPBMarketRuleRequest()
request.marketRuleID = 26
try await api.sendRequest(request)

for await response in api.messages() {
    if case .marketRule(let ruleID, let increments) = response, ruleID == 26 {
        for step in increments {
            print("from \(step.lowEdge): increment \(step.increment)")
        }
        break
    }
}
```

Each `IBPBPriceIncrement` means: for prices at or above `lowEdge`, the price must be a multiple of `increment`.
Use this to round limit prices before placing orders. Rule ids are not request ids, and the request has no
`reqID`.

## Topics

- <doc:ContractDetails>
- <doc:PlacingOrders>
