# LostArkAPI

A Swift Package SDK for the [Lost Ark OpenAPI](https://developer-lostark.game.onstove.com) — zero dependencies, built on `URLSession` and `async/await`.

![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange) ![iOS 16+](https://img.shields.io/badge/iOS-16%2B-blue) ![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue) ![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen) ![License MIT](https://img.shields.io/badge/License-MIT-lightgrey)

## Overview

LostArkAPI wraps the official Lost Ark REST API into a clean Swift interface. Create a single `LostArkClient`, call any endpoint with `async/await`, and get back strongly typed model values — no manual JSON parsing, no Combine required. All network errors, HTTP status codes, and rate-limit headers are mapped to a single `LostArkError` enum so your error handling is predictable.

## Requirements

| Requirement | Version |
|-------------|---------|
| Swift | 5.9+ |
| iOS | 16+ |
| macOS | 13+ |
| Xcode | 15+ |

## Installation

### Swift Package Manager (Xcode)

1. Open your project in Xcode.
2. Go to **File → Add Package Dependencies...**
3. Paste the repository URL into the search field and press **Return**.
4. Set the dependency rule to **Up to Next Major Version** starting from `1.0.0`.
5. Click **Add Package**, then add `LostArkAPI` to your target.

### Swift Package Manager (Package.swift)

```swift
// Package.swift
dependencies: [
    // TODO: Replace REPO_OWNER with this repository owner if your local clone has no git remote configured.
    .package(url: "https://github.com/REPO_OWNER/lostark-openapi-ios.git", from: "1.0.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: ["LostArkAPI"]
    )
]
```

## Getting Started

Get an API key from the [Lost Ark Developer Portal](https://developer-lostark.game.onstove.com), then:

```swift
import LostArkAPI

let client = LostArkClient(
    configuration: LostArkConfiguration(apiKey: "your-api-key-here")
)

do {
    let profile = try await client.armoryProfile(for: "아르떼미스")
    print("\(profile.characterName) — \(profile.characterClassName)")
    print("Item level: \(profile.itemAvgLevel)")
} catch LostArkError.notFound {
    print("Character not found — check spelling and case")
} catch {
    print("Request failed: \(error)")
}
```

## API Reference

### LostArkClient

```swift
public final class LostArkClient {
    public init(configuration: LostArkConfiguration)
    public var lastRateLimitInfo: RateLimitInfo? { get }
}
```

`LostArkConfiguration` takes your API key and an optional `baseURL` (defaults to `https://developer-lostark.game.onstove.com`).

---

### Characters

Fetch all characters on the same account as the named character.

```swift
let siblings = try await client.siblings(of: "아르떼미스")
// -> [CharacterSummary]
```

| Method | Return Type | Endpoint |
|--------|-------------|----------|
| `siblings(of:)` | `[CharacterSummary]` | `GET /characters/{name}/siblings` |

---

### Armory

The armory methods let you fetch a character's full data in one call or pull individual sections to minimise bandwidth.

```swift
// Everything in one request
let full = try await client.armory(for: "아르떼미스")

// Individual sections — only fetch what you need
let profile    = try await client.armoryProfile(for: "아르떼미스")
let equipment  = try await client.armoryEquipment(for: "아르떼미스")
let avatars    = try await client.armoryAvatars(for: "아르떼미스")
let skills     = try await client.armoryCombatSkills(for: "아르떼미스")
let engravings = try await client.armoryEngravings(for: "아르떼미스")
let cards      = try await client.armoryCards(for: "아르떼미스")
let gems       = try await client.armoryGems(for: "아르떼미스")
let colosseum  = try await client.armoryColosseum(for: "아르떼미스")
let collectibles = try await client.armoryCollectibles(for: "아르떼미스")
let arkPassive = try await client.arkPassive(for: "아르떼미스")
```

| Method | Return Type | Endpoint |
|--------|-------------|----------|
| `armory(for:)` | `ArmoryCharacter` | `GET /armories/characters/{name}` |
| `armoryProfile(for:)` | `ArmoryProfile` | `GET /armories/characters/{name}/profiles` |
| `armoryEquipment(for:)` | `[ArmoryEquipment]` | `GET /armories/characters/{name}/equipment` |
| `armoryAvatars(for:)` | `[ArmoryAvatar]` | `GET /armories/characters/{name}/avatars` |
| `armoryCombatSkills(for:)` | `[ArmoryCombatSkill]` | `GET /armories/characters/{name}/combat-skills` |
| `armoryEngravings(for:)` | `ArmoryEngraving` | `GET /armories/characters/{name}/engravings` |
| `armoryCards(for:)` | `ArmoryCard` | `GET /armories/characters/{name}/cards` |
| `armoryGems(for:)` | `ArmoryGem` | `GET /armories/characters/{name}/gems` |
| `armoryColosseum(for:)` | `ArmoryColosseum` | `GET /armories/characters/{name}/colosseums` |
| `armoryCollectibles(for:)` | `[ArmoryCollectible]` | `GET /armories/characters/{name}/collectibles` |
| `arkPassive(for:)` | `ArkPassive` | `GET /armories/characters/{name}/arkpassive` |

---

### Market

```swift
// Search active listings by item name, tier, grade, or category
let page = try await client.searchMarket(
    MarketSearchRequest(itemName: "명예의 파편", itemTier: 3)
)
for item in page.items ?? [] {
    print("\(item.name) — min price: \(item.currentMinPrice)")
}

// Price history for a specific item (use the numeric item ID)
let history = try await client.marketItemHistory(itemId: 66102504)

// Available filter metadata (categories, grades, tiers)
let options = try await client.marketOptions()

// Recently completed trades
let trades = try await client.recentTrades(
    MarketTradeRequest(categoryCode: 40000, sortCondition: .desc)
)
```

| Method | Return Type | Endpoint |
|--------|-------------|----------|
| `marketOptions()` | `MarketOptions` | `GET /markets/options` |
| `marketItemHistory(itemId:)` | `[MarketItem]` | `GET /markets/items/{id}` |
| `searchMarket(_:)` | `MarketItemPage` | `POST /markets/items` |
| `recentTrades(_:)` | `MarketItemPage` | `POST /markets/trades` |

**`MarketSearchRequest` parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `sort` | `SortField` | `.currentMinPrice` | Sort field |
| `sortCondition` | `SortCondition` | `.desc` | `.asc` or `.desc` |
| `categoryCode` | `Int?` | `nil` | Item category |
| `itemTier` | `Int?` | `nil` | 1, 2, or 3 |
| `itemGrade` | `String?` | `nil` | e.g. `"유물"` |
| `itemName` | `String?` | `nil` | Partial name search |
| `characterClass` | `String?` | `nil` | Class filter |
| `pageNo` | `Int` | `1` | 1-based page number |

---

### Auction

```swift
// Search active auction listings
let auctions = try await client.searchAuctions(
    AuctionSearchRequest(itemGrade: "유물", itemTier: 3, sort: .buyPrice)
)
for item in auctions.items ?? [] {
    let buyNow = item.auctionInfo.buyPrice.map { "즉시구매: \($0)골드" } ?? "즉시구매 없음"
    print("\(item.name) — \(buyNow)")
}

// Available filter metadata
let options = try await client.auctionOptions()
```

| Method | Return Type | Endpoint |
|--------|-------------|----------|
| `auctionOptions()` | `AuctionOptions` | `GET /auctions/options` |
| `searchAuctions(_:)` | `AuctionItemPage` | `POST /auctions/items` |

---

### Game Contents

```swift
// Weekly event calendar with start times and reward items
let events = try await client.calendar()
for event in events {
    print("\(event.contentsName) — item level \(event.minItemLevel)")
    print("Start times: \(event.startTimes ?? [])")
}
```

| Method | Return Type | Endpoint |
|--------|-------------|----------|
| `calendar()` | `[CalendarEvent]` | `GET /gamecontents/calendar` |

---

### News

```swift
// Notices — filter by type: "공지", "점검", "상점", or "이벤트"
let maintenance = try await client.notices(type: "점검")
let searchResult = try await client.notices(searchText: "패치", type: "공지")

// In-game events with thumbnails and date ranges
let events = try await client.events()

// Push notification alarms
let alarms = try await client.alarms()
```

| Method | Parameters | Return Type | Endpoint |
|--------|-----------|-------------|----------|
| `notices(searchText:type:)` | Both optional | `[Notice]` | `GET /news/notices` |
| `events()` | — | `[NewsEvent]` | `GET /news/events` |
| `alarms()` | — | `[Alarm]` | `GET /news/alarms` |

---

## Models

### CharacterSummary

| Property | Type | Description |
|----------|------|-------------|
| `serverName` | `String` | Server (e.g. `"루페온"`) |
| `characterName` | `String` | Character name |
| `characterLevel` | `Int` | Adventure level |
| `characterClassName` | `String` | Class name in Korean |
| `itemAvgLevel` | `String` | Average item level string |
| `itemMaxLevel` | `String` | Max item level string |

### ArmoryProfile

Extends `CharacterSummary` fields with:

| Property | Type | Description |
|----------|------|-------------|
| `attackPower` | `Int?` | Base attack power |
| `maxHp` | `Int?` | Maximum HP |
| `title` | `String?` | Equipped title |
| `guildName` | `String?` | Guild membership |

### ArmoryCharacter

The full-armory aggregate. All properties are optional since the API may omit sections:

| Property | Type |
|----------|------|
| `armoryProfile` | `ArmoryProfile?` |
| `armoryEquipment` | `[ArmoryEquipment]?` |
| `armorySkills` | `[ArmoryCombatSkill]?` |
| `armoryEngraving` | `ArmoryEngraving?` |
| `armoryCard` | `ArmoryCard?` |
| `armoryGem` | `ArmoryGem?` |
| `colosseumInfo` | `ArmoryColosseum?` |
| `collectibles` | `[ArmoryCollectible]?` |
| `arkPassive` | `ArkPassive?` |

### MarketItem / MarketItemPage

`MarketItemPage` provides `pageNo`, `pageSize`, and `totalCount` for pagination alongside `items: [MarketItem]?`.

| Property | Type | Description |
|----------|------|-------------|
| `id` | `Int` | Unique item ID |
| `name` | `String` | Item name |
| `grade` | `String` | Rarity grade |
| `currentMinPrice` | `Int` | Current cheapest listing |
| `yesterdayAvgPrice` | `Double` | Yesterday's average price |
| `bundleCount` | `Int` | Units per bundle |

### AuctionItem

`AuctionItem.auctionInfo` carries all bid/buy data:

| Property | Type | Description |
|----------|------|-------------|
| `startPrice` | `Int` | Minimum starting bid |
| `buyPrice` | `Int?` | Instant buy-now price (nil if not set) |
| `bidPrice` | `Int` | Current highest bid |
| `endDate` | `String` | ISO-8601 expiry date string |
| `bidCount` | `Int` | Number of bids placed |

### CalendarEvent

| Property | Type | Description |
|----------|------|-------------|
| `categoryName` | `String` | Category (e.g. `"군단장 레이드"`) |
| `contentsName` | `String` | Content name |
| `minItemLevel` | `Int` | Entry item level requirement |
| `startTimes` | `[String]?` | Scheduled start times |
| `rewardItems` | `[RewardItem]?` | Potential reward items |

### Notice

| Property | Type | Description |
|----------|------|-------------|
| `id` | `Int` | Notice ID |
| `title` | `String` | Notice title |
| `url` | `String` | Link to full notice |
| `date` | `String` | Publication date |
| `type` | `String` | Notice category |

---

## Error Handling

All errors are thrown as `LostArkError`, which is `Equatable` for easy testing.
Equality is defined for every case, and associated values are compared when present:

```swift
do {
    let profile = try await client.armoryProfile(for: "아르떼미스")
    print(profile.characterName)
} catch LostArkError.unauthorized {
    // API key is missing or invalid
    showAlert("API 키를 확인해주세요")
} catch LostArkError.notFound {
    // Character name is wrong or does not exist on any server
    showAlert("캐릭터를 찾을 수 없습니다")
} catch LostArkError.rateLimitExceeded(let resetAt) {
    // 429 — too many requests. resetAt is parsed from X-RateLimit-Reset header.
    let seconds = Int(resetAt.timeIntervalSinceNow)
    showAlert("\(seconds)초 후 다시 시도해주세요")
} catch LostArkError.decodingError(let detail) {
    // JSON shape changed — likely needs an SDK update
    print("Decoding failed: \(detail)")
} catch LostArkError.httpError(let code, let message) {
    print("HTTP \(code): \(message ?? "unknown error")")
} catch LostArkError.networkError(let reason) {
    // URLSession-level failure (no connectivity, timeout, etc.)
    print("Network: \(reason)")
}
```

| Case | Trigger |
|------|---------|
| `.unauthorized` | HTTP 401 — bad or missing API key |
| `.notFound` | HTTP 404 — character or resource does not exist |
| `.rateLimitExceeded(resetAt:)` | HTTP 429 — rate limit hit |
| `.httpError(statusCode:message:)` | Any other non-2xx response |
| `.decodingError(String)` | Response JSON could not be decoded |
| `.networkError(String)` | URLSession threw before a response was received |
| `.invalidConfiguration(String)` | URL could not be constructed from the given path |

---

## Rate Limiting

The Lost Ark API allows **100 requests per minute** per API key. After each successful (2xx) response, the SDK parses `X-RateLimit-Limit`, `X-RateLimit-Remaining`, and `X-RateLimit-Reset`, then stores them in `client.lastRateLimitInfo`.

`lastRateLimitInfo` is a **shared, client-level snapshot** (not request-scoped):

- Failed responses do **not** replace the snapshot.
- With concurrent requests, the last successful response to finish wins.

```swift
let profile = try await client.armoryProfile(for: "아르떼미스")

if let info = client.lastRateLimitInfo {
    print("Used \(info.limit - info.remaining) of \(info.limit) requests")
    print("Window resets at \(info.resetAt)")
}
```

A practical retry pattern using Swift Concurrency:

```swift
func fetchWithRetry(characterName: String) async throws -> ArmoryProfile {
    do {
        return try await client.armoryProfile(for: characterName)
    } catch LostArkError.rateLimitExceeded(let resetAt) {
        let delay = max(resetAt.timeIntervalSinceNow, 1)
        try await Task.sleep(for: .seconds(delay))
        return try await client.armoryProfile(for: characterName) // one retry
    }
}
```

Proactive throttling — pause before you hit the wall:

```swift
if let info = client.lastRateLimitInfo, info.remaining < 5 {
    let delay = info.resetAt.timeIntervalSinceNow
    if delay > 0 {
        try await Task.sleep(for: .seconds(delay))
    }
}
```

---

## Testing

`URLSessionProtocol` is the seam used internally by `HTTPClient`. Your test target can inject a `MockURLSession` via the package-internal `LostArkClient.init(httpClient:)` initialiser (available with `@testable import`):

```swift
import XCTest
@testable import LostArkAPI

final class ArmoryProfileTests: XCTestCase {
    func test_armoryProfile_decodesCorrectly() async throws {
        // Arrange
        let json = """
        {
            "CharacterName": "아르떼미스",
            "CharacterLevel": 60,
            "CharacterClassName": "워로드",
            "ServerName": "루페온",
            "ItemAvgLevel": "1,650.00",
            "ItemMaxLevel": "1,680.00"
        }
        """.data(using: .utf8)!

        let session = MockURLSession()
        session.stubbedData = json
        session.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!

        let config = LostArkConfiguration(apiKey: "test-key")
        let httpClient = HTTPClient(configuration: config, session: session)
        let client = LostArkClient(httpClient: httpClient)

        // Act
        let profile = try await client.armoryProfile(for: "아르떼미스")

        // Assert
        XCTAssertEqual(profile.characterName, "아르떼미스")
        XCTAssertEqual(profile.characterClassName, "워로드")
        XCTAssertEqual(profile.itemAvgLevel, "1,650.00")
    }
}
```

`MockURLSession` supports three stubs:

| Property | Purpose |
|----------|---------|
| `stubbedData` | Raw `Data` returned as the response body |
| `stubbedResponse` | The `URLResponse` (use `HTTPURLResponse` to control status codes) |
| `stubbedError` | Set to non-nil to simulate a network failure |

---

## Known Limitations

- **`MarketTradeRequest` mirrors `MarketSearchRequest`**: The two request types have identical shapes. A future version may unify them into a single type with a usage context parameter.
- **Date strings are not `Date`**: `CalendarEvent.startTimes`, `AuctionItem.AuctionInfo.endDate`, and `Notice.date` are `String` values. Parse them with `ISO8601DateFormatter` or `DateFormatter` as needed.
- **`AuctionItem.id` is computed**: It concatenates `name + startPrice`, which is not guaranteed to be stable across paginated results.

---

## License

MIT. See [LICENSE](LICENSE) for details.
