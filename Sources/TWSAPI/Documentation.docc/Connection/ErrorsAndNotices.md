# Errors and notices

Reading what the gateway reports back, and telling failures from informational messages.

## Overview

The gateway answers a failed request with an error message instead of data. In this library that is
``Response/error(requestID:code:message:)`` in the normal response stream:

```swift
case .error(let requestID, let code, let message):
    print("request \(requestID) failed: \(code) \(message)")
```

`requestID` is the `reqID` of the request that failed, or the order id for a rejected order.

### Notices are not failures

A negative `requestID` means the message is not tied to any request. These are connectivity and data-farm
notices, and many of them are informational. ``Connection`` classifies the known ones and delivers them as
``Response/status(_:)`` instead:

| Code | Event |
| --- | --- |
| 1100 | ``ConnectionEvent/gatewayOffline`` |
| 1101 | ``ConnectionEvent/gatewayOnline(dataLost:)`` with `dataLost: true` |
| 1102 | ``ConnectionEvent/gatewayOnline(dataLost:)`` with `dataLost: false` |
| 1300 | ``ConnectionEvent/portReset(newPort:)`` |
| 2103, 2104, 2108 | Market data farm disconnected, OK, inactive |
| 2105, 2106, 2107 | Historical data farm disconnected, OK, inactive |
| 2157, 2158 | Security definition farm disconnected, OK |
| anything else below zero | ``ConnectionEvent/notice(code:message:)`` |

The 2100-series messages mean a farm connection changed. They do not mean your request failed.

### Common request errors

The official reference lists several hundred codes. These come up most often:

| Code | Meaning |
| --- | --- |
| 100 | Message rate exceeded. Built-in pacing should prevent this. See <doc:PacingAndLimits>. |
| 162 | Historical market data service error, for example a pacing violation. |
| 200 | No security definition found, or the contract description is ambiguous. |
| 201 | Order rejected. The message says why. |
| 202 | Order cancelled. |
| 309 | More than three distinct market depth requests. |
| 321, 322 | Server error while validating or processing an API request. |
| 354 | Not subscribed to the market data. |
| 10167 | Delayed data is being shown because live data is not available. |
| 10197 | No market data during a competing session (paper and live logged in together). |

### Connection errors

Failures of the library itself are thrown as ``ConnectionError``, from `connect()`, `sendRequest(_:)` and
`nextOrderID()`. They include `notConnected`, `alreadyConnected`, `connectionFailed(_:)` and the handshake and
server-version errors.

```swift
do {
    try await api.sendRequest(request)
} catch ConnectionError.notConnected {
    // Not connected, or between reconnect attempts.
}
```

## Topics

- ``ConnectionError``
- ``ConnectionEvent``
- ``Response/error(requestID:code:message:)``
