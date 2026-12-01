# ``TWSAPI``

An async/await Swift client for the Interactive Brokers TWS API, built on SwiftNIO.

## Overview

TWSAPI talks to Trader Workstation or IB Gateway over the protobuf-based TWS socket protocol. It follows the
official API's concepts and naming, but not its client design:

- **Requests are structs.** Every operation is a `Request` value (`IBPBMarketDataRequest`,
  `IBPBHistoricalDataRequest`, …) that you fill in and pass to ``Connection/sendRequest(_:)``. There is no
  `EClient` with a method per call.
- **Responses are one stream.** ``Connection/messages()`` is an `AsyncStream` of ``Response`` values. It replaces
  the `EWrapper` callbacks and lives across reconnects.
- **Models are generated.** The `IBPB…` types in `TWSModels` are generated from IB's official protobuf schema, so
  their fields match the official reference. The reference's `Contract`, `Order` and friends are
  `IBPBContract`, `IBPBOrder` and so on.
- **Connection is different.** Handshake, start-up, reconnecting and link-status reporting are handled by
  ``Connection`` and are not the same as in the official clients. Follow these pages, not IB's, for anything
  about connecting.
- **Operations are types you can find.** Start typing `IBPB` and `Request` in your editor to see
	what you can ask for. There is no client class to learn and no callbacks to override.
- **One enum describes every reply.** A `switch` over ``Response`` shows everything the gateway can
	send, and the compiler tells you which cases you haven't handled.
- **Requests and payloads share protocols.** Related types conform to common protocols, so
	position-like or request-like values can go through one code path.

The pages below summarise each area of the official reference and show how to do it with this library. Where the
two differ, this library's behaviour is what is described.

This is not an official product and is not affiliated with or endorsed by Interactive Brokers.


## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Connecting>
- <doc:RequestsAndResponses>
- <doc:ErrorsAndNotices>
- <doc:PacingAndLimits>
	
### Connection

- ``Connection``
- ``Connection/Configuration``
- ``ReconnectPolicy``
- ``ConnectionEvent``
- ``ConnectionError``
	
### Requests and responses

- ``Request``
- ``UserRequest``
- ``CancellableRequest``
- ``Response``
- ``RequestType``
- ``TickEvent``

### Contracts

- <doc:Contracts>
- <doc:ContractDetails>
- <doc:SymbolSearch>
- <doc:OptionChains>
- <doc:MarketRules>

### Account and portfolio

- <doc:AccountUpdates>
- <doc:Positions>
- <doc:ProfitAndLoss>

### Market data

- <doc:MarketData>
- <doc:MarketDataTypes>
- <doc:MarketDepth>
- <doc:TickByTick>
- <doc:RealTimeBars>
- <doc:OptionsAndGreeks>
- <doc:Scanners>
- <doc:News>

### Historical data

- <doc:HistoricalBars>
- <doc:HeadTimestamp>
- <doc:Histograms>
- <doc:HistoricalTicks>

### Orders

- <doc:PlacingOrders>
- <doc:ModifyingAndCancellingOrders>
- <doc:OrderStatusAndExecutions>
- <doc:ExercisingOptions>

### Corporate events

- <doc:WallStreetHorizon>

### Enumerations

- ``SecuritiesType``
- ``IDType``
- ``Action``
- ``OrderType``
- ``TimeInForce``
- ``OrderStatus``
- ``BarSize``
- ``BarSource``
- ``WhatToShow``
- ``MarketDataType``
- ``TickByTickType``


## Unsupported Features

`TWSModels` contains every message generated from IB's schema, so the request types for these features exist and
can be sent. What is missing is decoding of the gateway's answers into ``Response``. The library drops incoming
messages it does not decode, so these requests currently produce no usable result.

Not decoded into ``Response`` today:

- Account summary (`IBPBAccountSummaryRequest`) and the single-account updates (`IBPBAccountDataRequest`). Use
  multi-account updates instead: <doc:AccountUpdates>.
- Non-multi positions (`IBPBPositionsRequest`). Use `IBPBPositionsMultiRequest`: <doc:Positions>.
- Option computations (implied volatility and Greeks), calculated or streamed: <doc:OptionsAndGreeks>.
- News providers, news articles, historical news and tick news. <doc:News> lists what does work.
- Family codes, smart components and soft-dollar tiers.
- Financial advisor groups, profiles and allocations.
- Fundamental data, user info and configuration responses.
- Historical schedule responses.
- Display groups.
