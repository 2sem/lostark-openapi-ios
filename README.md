# LostArkAPI

A Swift Package SDK for the [Lost Ark OpenAPI](https://developer-lostark.game.onstove.com).  
Zero dependencies — built on `URLSession` and `async/await`.

## Requirements

- iOS 16+ / macOS 13+
- Swift 5.9+
- Xcode 15+

## Installation

### Swift Package Manager

```swift
// In Package.swift:
dependencies: [
    .package(url: "https://github.com/<org>/lostark-openapi-ios.git", from: "1.0.0")
]

// In your target:
.target(
    name: "MyApp",
    dependencies: ["LostArkAPI"]
)
```

Or add it via Xcode: **File → Add Package Dependencies…** and enter the repository URL.

## Quick Start

```swift
import LostArkAPI

let client = LostArkClient(configuration: .init(apiKey: "YOUR_API_KEY"))
```

## Endpoints

### Characters

```swift
// All characters on the same account
let siblings = try await client.siblings(of: "캐릭터이름")
```

### Armory

```swift
// Full profile (all data in one call)
let armory = try await client.armory(for: "캐릭터이름")

// Individual sections
let profile    = try await client.armoryProfile(for: "캐릭터이름")
let equipment  = try await client.armoryEquipment(for: "캐릭터이름")
let avatars    = try await client.armoryAvatars(for: "캐릭터이름")
let skills     = try await client.armoryCombatSkills(for: "캐릭터이름")
let engravings = try await client.armoryEngravings(for: "캐릭터이름")
let cards      = try await client.armoryCards(for: "캐릭터이름")
let gems       = try await client.armoryGems(for: "캐릭터이름")
let colosseum  = try await client.armoryColosseum(for: "캐릭터이름")
let collectibles = try await client.armoryCollectibles(for: "캐릭터이름")
let arkPassive = try await client.arkPassive(for: "캐릭터이름")
```

### Market

```swift
// Search active listings
let page = try await client.searchMarket(
    MarketSearchRequest(itemName: "명예의 파편", itemTier: 3)
)

// Price history for a specific item
let history = try await client.marketItemHistory(itemId: 66102504)

// Available filter options
let options = try await client.marketOptions()

// Recent trades
let trades = try await client.recentTrades(MarketTradeRequest(categoryCode: 40000))
```

### Auction

```swift
// Search active auction listings
let auctions = try await client.searchAuctions(
    AuctionSearchRequest(itemGrade: "유물", itemTier: 3)
)

// Available filter metadata
let auctionOptions = try await client.auctionOptions()
```

### Game Contents

```swift
// Weekly event calendar
let calendar = try await client.calendar()
for event in calendar {
    print("\(event.contentsName) — item level \(event.minItemLevel)")
}
```

### News

```swift
// Notices (optional type filter: "공지", "점검", "상점", "이벤트")
let notices = try await client.notices(type: "점검")

// Events with thumbnails and dates
let events = try await client.events()

// Push alarms
let alarms = try await client.alarms()
```

## Error Handling

```swift
do {
    let profile = try await client.armoryProfile(for: "캐릭터이름")
} catch LostArkError.notFound {
    print("Character not found — check spelling and case")
} catch LostArkError.rateLimitExceeded(let resetAt) {
    let wait = resetAt.timeIntervalSinceNow
    print("Rate limited. Retry in \(Int(wait))s")
} catch LostArkError.unauthorized {
    print("Invalid API key")
} catch LostArkError.httpError(let code, let message) {
    print("HTTP \(code): \(message ?? "unknown")")
}
```

## Rate Limit Info

After each request, rate-limit headers are exposed:

```swift
let profile = try await client.armoryProfile(for: "캐릭터이름")

if let info = client.httpClient.lastRateLimitInfo {
    print("Remaining: \(info.remaining)/\(info.limit)")
    print("Resets at: \(info.resetAt)")
}
```

## Notes

- Character names are case-sensitive and automatically percent-encoded.
- Auth header uses lowercase `bearer` as required by the API.
- Rate limit: 100 req/min per API key. On HTTP 429, `LostArkError.rateLimitExceeded(resetAt:)` is thrown with the exact reset time from the response headers.
