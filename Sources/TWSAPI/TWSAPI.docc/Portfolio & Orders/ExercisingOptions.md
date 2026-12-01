# Exercising options

Exercising or letting an option lapse through the API.

## Overview

`IBPBExerciseOptionsRequest` exercises a held option position or lets it lapse. It uses an order id like an
order does, so take one from ``Connection/nextOrderID()``.

```swift
var request = IBPBExerciseOptionsRequest()
request.orderID = try await api.nextOrderID()
request.contract = optionContract       // fully specified option
request.exerciseAction = 1              // 1 exercise, 2 lapse
request.exerciseQuantity = 1
request.account = "U1234567"
request.override = false                // true overrides the system's default action
try await api.sendRequest(request)
```

Progress is reported as order status, see <doc:OrderStatusAndExecutions>.

- The option must be held in the account. Exercise follows the normal exercise rules and cut-off times.
- With `override` set to `0` (false) the system applies its default action, so set it to `true` to force yours.
- Exercises can be reviewed in the executions list. The `optExerciseOrLapseType` field on an execution marks them.

## Topics

- <doc:OrderStatusAndExecutions>
- <doc:Positions>
