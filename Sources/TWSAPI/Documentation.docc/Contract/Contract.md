# Contracts

Describing an instrument with `IBPBContract`.

## Overview

`IBPBContract` is the reference's `Contract`. It works in two modes:

- **As a query**, you give enough identifying fields for the gateway to resolve one instrument.
- **As a pointer**, a contract returned by the gateway is fully resolved. Its `conID` identifies it exactly.

Resolve your trading universe once at start-up with <doc:ContractDetails>, then reuse the resolved contracts for
market data and orders.

### Building a contract

Typed helpers sit next to the raw string fields: `type` for `secType`, `idType` for `secIDType` and
`executionRight` for `right`.

```swift
// Stock
var stock = IBPBContract()
stock.symbol = "AAPL"
stock.type = .stock
stock.exchange = "SMART"
stock.currency = "USD"

// By contract id: the most precise form
// - Note: contract's conID may change over time due the corporate actions. 
var byID = IBPBContract()
byID.conID = 265598
byID.exchange = "SMART"

// By external id: ISIN, CUSIP, FIGI or RIC
var byISIN = IBPBContract()
byISIN.type = .stock
byISIN.idType = .isin
byISIN.currency = "USD"
byISIN.exchange = "SMART"
byISIN.secID = "US0378331005"

// Option
var option = IBPBContract()
option.type = .option
option.symbol = "AAPL"
option.currency = "USD"
option.exchange = "SMART"
option.lastTradeDateOrContractMonth = "20261218"
option.strike = 250
option.executionRight = .call
option.multiplier = 100

// Future
var future = IBPBContract()
future.type = .future
future.symbol = "ES"
future.currency = "USD"
future.exchange = "CME"
future.lastTradeDateOrContractMonth = "202612"

// Forex
var forex = IBPBContract()
forex.type = .forex
forex.symbol = "EUR"
forex.currency = "USD"
forex.exchange = "IDEALPRO"
```

Useful fields:

| Field | Meaning |
| --- | --- |
| `conID` | IB's unique contract id. Enough on its own, with an exchange. |
| `symbol`, `localSymbol` | Underlying symbol and the exchange-specific symbol. |
| `type` (`secType`) | ``SecuritiesType``: stock, option, future, forex, index, bond, … |
| `exchange`, `primaryExch` | Routing exchange (`SMART` for smart routing) and the primary listing exchange. Use `primaryExch` to resolve a symbol that trades on several exchanges. |
| `currency` | Quote currency. |
| `lastTradeDateOrContractMonth` | `yyyyMM` or `yyyyMMdd`. |
| `strike`, `executionRight`, `multiplier` | Option and future-option details. |
| `tradingClass` | Disambiguates contracts that share a symbol and expiry. |
| `includeExpired` | Include expired contracts in a contract details lookup. |
| `comboLegs` | Legs of a `BAG` (combo) contract. |

An ambiguous or too-sparse description returns error 200. Add fields until the lookup resolves to one contract.

### Finding a contract in TWS

Right-click a market data line in TWS and open **Contract Description**. It shows the contract id, exchange and
symbols that the API expects. A description that works in TWS works as a query here.

## Topics

- <doc:ContractDetails>
- <doc:SymbolSearch>
- <doc:OptionChains>
- ``SecuritiesType``
- ``IDType``
- ``ExecutionRight``
