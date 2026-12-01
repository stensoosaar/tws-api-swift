# Pacing and limits

Request rates and subscription limits the gateway enforces.

## Request pacing

The gateway limits how fast a client may send requests: your *maximum market data lines* divided by
two, per second. With the default 100 lines that is **50 requests per second**; with 200 lines it is 100.
IB counts only the request that starts a subscription, not the data that streams back. If you exceed the
limit, the gateway either answers with error 100 (after three breaches it ends the session) or, when
*Reject messages above maximum allowed message rate* is unchecked in its API settings, slows you down
itself.

`Connection` paces outgoing messages for you. It queues them and writes them in the order you sent
them, never more than `maxMessagesPerSecond` (default 50) in any 1 second window. Up to 50 messages
can go out at once, and the sustained rate stays just under 48 per second. 


## Market data lines

Streaming market data, depth and tick-by-tick subscriptions use market data lines. A default account has 100.
Subscriptions you do not cancel keep using a line, so always send the matching `IBPBCancel…` request.

- Tick-by-tick subscriptions are limited to 5% of your market data lines.
- Market depth is limited to three distinct requests (error 309).

## Historical data

Pacing applies to historical requests, and bars of 30 seconds or smaller are the strictest. Avoid:

- identical requests within 15 seconds,
- six or more requests for the same contract, exchange and tick type within two seconds,
- more than 60 requests in any ten-minute window. `BID_ASK` requests count twice.

Historical data is not available for some instruments: bars of 30 seconds or smaller older than six months,
expired options and FOPs, expired futures older than two years, combos, and securities that no longer trade.

## Other limits

- Live data through the API needs a market data subscription, unless you ask for delayed data. See
  <doc:MarketDataTypes>.
- OSE exchange data is available only 15 minutes delayed.
- Paper trading accounts have their own data and execution limitations.
- You can use several connections, but the limits above are per account, not per connection.

## Topics

- <doc:MarketData>
- <doc:HistoricalBars>
- <doc:ErrorsAndNotices>
