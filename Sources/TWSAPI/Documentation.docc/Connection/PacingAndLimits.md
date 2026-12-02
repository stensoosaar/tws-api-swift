# Pacing and limits

Request rates and subscription limits the gateway enforces.

## Request pacing

Handled by ``Connection``. You do not need to throttle requests yourself. The connection queues outgoing messages
and sends them in order, never more than `Connection.Configuration.maxMessagesPerSecond` (default 50) in any one
second window. Set it to `nil` to turn pacing off.

The gateway's own limit is your market data lines divided by two, per second: 50 with the default 100 lines, 100
with 200. The built-in pacing keeps you under it, so error 100 should not occur.

## Your responsibilities

The connection reconnects by itself after a restart or socket drop. It does not resend your requests, so:

- **Re-request after a reconnect.** Subscriptions and open requests are gone after `.status(.connected(reconnect: true))`.
  Send them again. See <doc:Connecting>.
- **Historical data pacing.** The rules below are enforced by the gateway, and the connection does not track
  them. Space and deduplicate historical requests yourself.

## Market data lines

Streaming market data, depth and tick-by-tick subscriptions use market data lines. A default account has 100.
Subscriptions you do not cancel keep using a line, so always send the matching `IBPBCancel…` request.

- Tick-by-tick subscriptions are limited to 5% of your market data lines.
- Market depth is limited to three distinct requests (error 309).

## Historical data

Historical requests are rate-limited separately from other requests, and bars of 30 seconds or smaller are the
strictest. Avoid:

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
