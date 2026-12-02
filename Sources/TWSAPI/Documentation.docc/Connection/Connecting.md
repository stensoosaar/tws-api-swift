# Connecting

How a ``Connection`` is created, kept alive and closed.

## Overview

This is the part of the library that differs most from the official clients. There is no `EClient`/`EReader`
pair, no `eConnect`, and no message-processing thread to run. A ``Connection`` owns the socket, performs the
handshake and API start for you, and keeps itself up after that.

### Configure and connect

```swift
let configuration = Connection.Configuration(
    host: "127.0.0.1",
    port: 4002,
    reconnect: .default,
    connectTimeout: 15
)

let api = Connection(id: 100, with: configuration)
try await api.connect()
```

``Connection/connect()`` returns once the handshake is done and the gateway has sent both the managed accounts
and the next valid order id. The whole attempt is bounded by `connectTimeout`; on failure it throws
``ConnectionError``. Calling it on a connection that is already up throws ``ConnectionError/alreadyConnected``.

After connecting, ``Connection/managedAccounts`` and ``Connection/connectionTime`` are filled in.

`capabilities` and `options` map to the official `optionalCapabilities` and connect options. Leave them `nil`
unless IB asks you to set them.

### Read messages

``Connection/messages()`` returns a single `AsyncStream<Response>` for the whole life of the connection,
including reconnects. It is meant for one consumer. If several parts of your app need data, read it in one task
and route by `reqID`.

### Stay connected

After `connect()` succeeds, a broken socket triggers reconnecting according to
``Connection/Configuration/reconnect``:

| Policy | Behaviour |
| --- | --- |
| ``ReconnectPolicy/default`` | Retry forever, 1s, 2s, 4s … capped at 30s. |
| ``ReconnectPolicy/disabled`` | No reconnecting. A lost socket ends the stream. |
| Custom | Set `maxAttempts`, `initialDelay`, `maxDelay` and `multiplier`. |

The attempt counter restarts for each outage. When the policy gives up, the stream emits
``ConnectionEvent/reconnectFailed(attempts:reason:)`` and finishes.

Order ids from ``Connection/nextOrderID()`` never move backwards across a reconnect.

After a restart of TWS or IB Gateway or a socket drop, the connection reconnects and re-runs the API start for
you. It does not resend your requests. Market data, account updates, order streams and the like have to be
requested again: do that when `.status(.connected(reconnect: true))` arrives. If you see
``ConnectionEvent/reconnectFailed(attempts:reason:)``, the policy gave up and the stream has ended. Call
``Connection/connect()`` again to start a new session.

### React to link changes

Link changes are part of the response stream as `Response.status(_:)`, in order with your data:

```swift
for await response in api.messages() {
    switch response {
    case .status(.connected(let reconnect)):
        if reconnect {
            // The socket was re-established. Everything requested before is gone: request it again.
        }

    case .status(.lost), .status(.reconnecting), .status(.reconnectFailed):
        break   // the socket broke; reconnecting follows, or the stream ends after reconnectFailed

    case .status(.gatewayOffline):
        break   // the gateway lost its own link to IB (1100); the socket is still up

    case .status(.gatewayOnline(let dataLost)):
        if dataLost {
            // 1101: market data subscriptions were dropped, request them again
        }

    case .status(.farm(let farm, let status, let name)):
        break   // data farm notices (2103–2108, 2157–2158)

    case .status(.notice(let code, let message)):
        break   // any other notice that is not tied to a request

    default:
        break
    }
}
```

Two outages are deliberately told apart:

- **The socket broke** (`lost` → `reconnecting` → `connected(reconnect: true)`). All subscriptions and open
  requests are gone. Request them again.
- **The gateway lost its link to IB** (`gatewayOffline` → `gatewayOnline`). The socket stays up. Only market data
  needs to be requested again, and only when `dataLost` is `true`.

``Connection/connectionStatus`` and ``Connection/serviceStatus`` hold the last state seen, but they are not
synchronised for readers on other threads. Prefer `Response.status`.

### Disconnect

```swift
try await api.disconnect()
```

``Connection/disconnect()`` stops any reconnecting and finishes the message stream. Cancelling a Swift `Task`
does not disconnect and does not cancel subscriptions on the gateway. Send the cancel request first.

### Several clients

One gateway accepts several connections, each with its own client id. Extra connections help to keep a
high-volume market data loop away from account and order traffic. They do not raise any limit: market data lines
and pacing are enforced per account and shared by every client. See <doc:PacingAndLimits>.

Two client ids are special. The *master client id*, set in TWS under **Global Configuration › API › Settings**,
lets a connection see orders and executions from every API client. Without it you only see your own client's.
Client id `0` additionally receives trades made in TWS or through FIX; ``Response/orderBound(permID:clientID:orderID:)``
binds such orders to the client's order ids.

### Debugging

Set ``Connection/debug`` to `true` to print connection progress to the console.

## Topics

- ``Connection``
- ``Connection/Configuration``
- ``ReconnectPolicy``
- ``ConnectionEvent``
- ``ConnectionError``
