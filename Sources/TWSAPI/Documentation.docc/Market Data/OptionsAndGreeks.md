# Options and Greeks

Option pricing, implied volatility and Greeks.

## Overview

The official API reports option Greeks and model values through `tickOptionComputation`, either as part of an
option's market data stream or from an explicit calculation request. **This library does not decode those
messages yet**, so they never appear in ``TickEvent`` or ``Response``. See <doc:TWSAPI#Unsupported-Features>.

What does work today:

- Subscribing to an option with <doc:MarketData> gives prices, sizes, open interest and `Option…` ticks such as
  `OptionImpliedVolatility`, `OptionHistoricalVolatility`, `OptionCallVolume` and `OptionPutOpenInterest`
  (request them with generic ticks `100`, `101`, `104` and `106`).
- Historical implied volatility is available as bars with ``BarSource/impliedVolatility``.
- Chains come from <doc:OptionChains>.

The calculation requests exist and can be sent, but their answers are dropped:

```swift
var iv = IBPBCalculateImpliedVolatilityRequest()
iv.reqID = 60
iv.contract = optionContract
iv.optionPrice = 5.25
iv.underPrice = 150
try await api.sendRequest(iv)

var price = IBPBCalculateOptionPriceRequest()
price.reqID = 61
price.contract = optionContract
price.volatility = 0.25
price.underPrice = 150
try await api.sendRequest(price)
```

Cancel with `IBPBCancelCalculateImpliedVolatility` and `IBPBCancelCalculateOptionPrice`.

## Topics

- <doc:OptionChains>
- <doc:MarketData>
- <doc:TWSAPI#Unsupported-Features>
