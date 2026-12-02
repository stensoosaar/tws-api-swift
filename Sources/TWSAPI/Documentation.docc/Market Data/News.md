# News

IB news bulletins and contract news ticks.

## What is supported

| Feature | Status |
| --- | --- |
| IB news bulletins | Supported. |
| News ticks on a contract's market data | Supported, as ``TickEvent/News(_:)``. |
| News providers, news articles, historical news | Requests exist, answers are not decoded yet. See <doc:TWSAPI#Unsupported-Features>. |

## IB bulletins

Bulletins are exchange notices and system messages from IB.

```swift
var request = IBPBNewsBulletinsRequest()
request.allMessages = true      // also deliver bulletins that arrived earlier today
try await api.sendRequest(request)

for await response in api.messages() {
    if case .newsBulletins(let bulletin) = response {
        print(bulletin.newsMsgID, bulletin.newsMsgType, bulletin.newsMessage, bulletin.originatingExch)
    }
}
```

`newsMsgType` is `1` for a regular bulletin, `2` when an exchange is no longer available for trading, and `3` when
it is available again. Cancel with `IBPBCancelNewsBulletins`.

## News on a contract

Add the news generic tick to a market data request and news headlines arrive in the same stream as quotes:

```swift
var request = IBPBMarketDataRequest()
request.reqID = 120
request.contract = contract
request.genericTickList = "292"
try await api.sendRequest(request)
...
case .marketData(_, .News(let headline)):
    print(headline)
```

News needs the relevant news subscriptions on your account.

## Topics

- <doc:MarketData>
- <doc:TWSAPI#Unsupported-Features>
