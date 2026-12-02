# Positions

Open positions across accounts and models.

## Overview

`IBPBPositionsMultiRequest` streams positions for an account and optional model. The non-multi positions request
(`IBPBPositionsRequest`) is not decoded yet; see <doc:TWSAPI#Unsupported-Features>.

```swift
var request = IBPBPositionsMultiRequest()
request.reqID = 11
request.account = "U1234567"
try await api.sendRequest(request)

var positions: [Int32: IBPBPositionMulti] = [:]   // by contract id
loop: for await response in api.messages() {
    switch response {
    case .positionSize(let id, let position) where id == request.reqID:
        positions[position.contract.conID] = position
    case .positionSizeEnd(let id) where id == request.reqID:
        print("initial positions loaded: \(positions.count)")
    default:
        break
    }
}
```

An `IBPBPositionMulti` carries `account`, `modelCode`, `contract`, `position` (a decimal string) and `avgCost`.
After ``Response/positionSizeEnd(requestID:)`` the gateway keeps sending a message whenever a position changes. A
position that is closed arrives with a size of zero.

### Cancel

```swift
var cancel = IBPBCancelPositionsMulti()
cancel.reqID = request.reqID
try await api.sendRequest(cancel)
```

## Topics

- <doc:AccountUpdates>
- <doc:ProfitAndLoss>
