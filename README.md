# LostArkAPI

A zero-dependency Swift SDK for the official [Lost Ark OpenAPI](https://developer-lostark.game.onstove.com), designed for iOS/macOS apps using `async/await`.

![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange) ![iOS 16+](https://img.shields.io/badge/iOS-16%2B-blue) ![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue) ![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen) ![License MIT](https://img.shields.io/badge/License-MIT-lightgrey)

## Why this package

- One `LostArkClient` for all API domains (Characters, Armory, Market, Auction, Game Contents, News)
- Strongly typed models with predictable `LostArkError` failures
- `URLSession` + Swift Concurrency only (no additional runtime dependencies)

## Requirements

| Requirement | Version |
|-------------|---------|
| Swift | 5.9+ |
| iOS | 16+ |
| macOS | 13+ |
| Xcode | 15+ |

## Installation (Swift Package Manager)

### Xcode

1. **File → Add Package Dependencies...**
2. Paste this repository URL.
3. Select **Up to Next Major Version** from `1.0.0`.
4. Add `LostArkAPI` to your app target.

### Package.swift

```swift
dependencies: [
    // Safe default for initial/local setup when canonical remote owner is not finalized yet.
    .package(path: "../lostark-openapi-ios")
    // When your remote is ready, switch to:
    // .package(url: "https://github.com/<owner>/lostark-openapi-ios.git", from: "1.0.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: ["LostArkAPI"]
    )
]
```

## 5-minute quick start

```swift
import LostArkAPI

let client = LostArkClient(
    configuration: LostArkConfiguration(apiKey: "YOUR_API_KEY")
)

do {
    let profile = try await client.armoryProfile(for: "아르떼미스")
    print("\(profile.characterName) (\(profile.characterClassName))")
    print("Avg item level: \(profile.itemAvgLevel)")
} catch LostArkError.notFound {
    print("Character not found")
} catch {
    print("Request failed: \(error)")
}
```

## Common iOS integration flows

### 1) ViewModel-driven loading state

```swift
import Combine
import LostArkAPI

@MainActor
final class CharacterProfileViewModel: ObservableObject {
    @Published private(set) var profile: ArmoryProfile?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let client: LostArkClient

    init(client: LostArkClient) {
        self.client = client
    }

    func load(characterName: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            profile = try await client.armoryProfile(for: characterName)
        } catch LostArkError.notFound {
            errorMessage = "Character not found."
        } catch {
            errorMessage = "Failed to load profile: \(error.localizedDescription)"
        }
    }
}
```

### 2) Fetch only the armory sections your screen needs

```swift
async let profile = client.armoryProfile(for: "아르떼미스")
async let gems = client.armoryGems(for: "아르떼미스")

let (profileResult, gemResult) = try await (profile, gems)
print(profileResult.characterName, gemResult.gems?.count ?? 0)
```

### 3) Filter market results with paging

```swift
let firstPage = try await client.searchMarket(
    MarketSearchRequest(itemName: "명예의 파편", itemTier: 3, pageNo: 1)
)

let secondPage = try await client.searchMarket(
    MarketSearchRequest(itemName: "명예의 파편", itemTier: 3, pageNo: 2)
)

print(firstPage.totalCount, secondPage.items?.count ?? 0)
```

## Error handling

All thrown errors are `LostArkError` and the enum is `Equatable` for every case (including associated values where present).

| Error case | Meaning |
|------------|---------|
| `.unauthorized` | HTTP 401 |
| `.notFound` | HTTP 404 |
| `.rateLimitExceeded(resetAt:)` | HTTP 429 |
| `.httpError(statusCode:message:)` | Non-2xx except 401/404/429 |
| `.decodingError(String)` | Decoding failed for received JSON |
| `.networkError(String)` | Transport-level failure |
| `.invalidConfiguration(String)` | URL/configuration issue while building request |

Pattern-matching example:

```swift
do {
    _ = try await client.notices(type: "점검")
} catch LostArkError.rateLimitExceeded(let resetAt) {
    print("Retry after: \(resetAt)")
} catch LostArkError.httpError(let statusCode, let message) {
    print("HTTP \(statusCode): \(message ?? "-")")
}
```

## Rate limiting and retry guidance

The API commonly uses rate-limit headers (`X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset`).

`LostArkClient.lastRateLimitInfo` behavior:

- Shared snapshot at the **client level**
- Updated only from the most recent **successful 2xx** response
- Failed responses do **not** replace it
- Under concurrency, the **last successful completion** wins

Simple caller-managed retry:

```swift
func loadWithSingleRetry(client: LostArkClient, name: String) async throws -> ArmoryProfile {
    do {
        return try await client.armoryProfile(for: name)
    } catch LostArkError.rateLimitExceeded(let resetAt) {
        let wait = max(resetAt.timeIntervalSinceNow, 1)
        try await Task.sleep(for: .seconds(wait))
        return try await client.armoryProfile(for: name)
    }
}
```

There is no built-in automatic retry/backoff in the SDK; pacing is controlled by the caller.

## Known limitations and design choices

- **Tooltip-heavy armory fields are raw strings today** (`tooltip` in equipment/skills/cards/gems/engravings). Richer typed parsing is intentionally a future additive direction.
- **`MarketTradeRequest` and `MarketSearchRequest` currently mirror each other** (different intent, near-identical shape).
- **Some date-like fields remain strings** (for example `AuctionItem.AuctionInfo.endDate`, `Notice.date`, `CalendarEvent.startTimes`).
- **`AuctionItem.id` is computed** as `name + startPrice`; convenient for list identity but not a stable server identifier.

## Endpoint reference (compact)

### Characters

| Method | Returns | Endpoint |
|--------|---------|----------|
| `siblings(of:)` | `[CharacterSummary]` | `GET /characters/{name}/siblings` |

### Armory

| Method | Returns | Endpoint |
|--------|---------|----------|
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

### Market

| Method | Returns | Endpoint |
|--------|---------|----------|
| `marketOptions()` | `MarketOptions` | `GET /markets/options` |
| `marketItemHistory(itemId:)` | `[MarketItem]` | `GET /markets/items/{id}` |
| `searchMarket(_:)` | `MarketItemPage` | `POST /markets/items` |
| `recentTrades(_:)` | `MarketItemPage` | `POST /markets/trades` |

### Auction

| Method | Returns | Endpoint |
|--------|---------|----------|
| `auctionOptions()` | `AuctionOptions` | `GET /auctions/options` |
| `searchAuctions(_:)` | `AuctionItemPage` | `POST /auctions/items` |

### Game Contents

| Method | Returns | Endpoint |
|--------|---------|----------|
| `calendar()` | `[CalendarEvent]` | `GET /gamecontents/calendar` |

### News

| Method | Returns | Endpoint |
|--------|---------|----------|
| `notices(searchText:type:)` | `[Notice]` | `GET /news/notices` |
| `events()` | `[NewsEvent]` | `GET /news/events` |
| `alarms()` | `[Alarm]` | `GET /news/alarms` |

## Testing and development notes

- Run tests with `swift test`.
- This package’s own tests inject a mocked `URLSessionProtocol` via package-internal `LostArkClient.init(httpClient:)` (`@testable import LostArkAPI`).
- If you contribute docs/examples, keep API names aligned with the current public extensions on `LostArkClient`.

## License

MIT. See [LICENSE](LICENSE).
