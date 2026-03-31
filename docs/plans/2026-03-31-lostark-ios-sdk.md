# LostArk OpenAPI iOS SDK Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a Swift Package SDK for the Lost Ark OpenAPI covering all endpoints with async/await, Codable models, rate-limit awareness, and full unit test coverage.

**Architecture:** A single `LostArkAPI` library target in Swift Package Manager. Networking is handled by `URLSession` with a thin `HTTPClient` wrapper. All public APIs are `async throws` and return strongly-typed `Codable` models. Rate-limit headers are parsed and exposed; HTTP 429 is surfaced as `LostArkError.rateLimitExceeded(resetAt:)` so callers can decide retry behavior.

**Tech Stack:** Swift 5.9+, Swift Package Manager, URLSession, async/await, Codable, XCTest

---

## Package Layout

```
Sources/LostArkAPI/
  Configuration.swift
  LostArkClient.swift
  Networking/
    HTTPClient.swift
    Endpoint.swift
    RateLimitInfo.swift
  Models/
    Characters/
      CharacterSummary.swift
    Armory/
      ArmoryProfile.swift
      ArmoryEquipment.swift
      ArmoryAvatar.swift
      ArmoryCombatSkill.swift
      ArmoryEngraving.swift
      ArmoryCard.swift
      ArmoryGem.swift
      ArmoryColosseum.swift
      ArmoryCollectible.swift
      ArkPassive.swift
      ArkGrid.swift
      ArmoryCharacter.swift  (full profile aggregate)
    Market/
      MarketOptions.swift
      MarketItem.swift
      MarketSearchRequest.swift
      MarketTradeRequest.swift
    Auction/
      AuctionOptions.swift
      AuctionItem.swift
      AuctionSearchRequest.swift
    GameContents/
      CalendarEvent.swift
    News/
      Notice.swift
      Event.swift
      Alarm.swift
  Endpoints/
    CharactersAPI.swift
    ArmoryAPI.swift
    MarketAPI.swift
    AuctionAPI.swift
    GameContentsAPI.swift
    NewsAPI.swift
  Errors/
    LostArkError.swift
Tests/LostArkAPITests/
  HTTPClientTests.swift
  CharactersAPITests.swift
  ArmoryAPITests.swift
  MarketAPITests.swift
  AuctionAPITests.swift
  GameContentsAPITests.swift
  NewsAPITests.swift
  Mocks/
    MockURLSession.swift
    MockResponses.swift
```

---

### Task 1: Swift Package scaffold

**Files:**
- Create: `Package.swift`
- Create: `Sources/LostArkAPI/.gitkeep`
- Create: `Tests/LostArkAPITests/.gitkeep`

**Step 1: Create Package.swift**

```swift
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LostArkAPI",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "LostArkAPI", targets: ["LostArkAPI"]),
    ],
    targets: [
        .target(
            name: "LostArkAPI",
            path: "Sources/LostArkAPI"
        ),
        .testTarget(
            name: "LostArkAPITests",
            dependencies: ["LostArkAPI"],
            path: "Tests/LostArkAPITests"
        ),
    ]
)
```

**Step 2: Create placeholder source files so SPM resolves**

```bash
mkdir -p Sources/LostArkAPI Tests/LostArkAPITests
touch Sources/LostArkAPI/.gitkeep Tests/LostArkAPITests/.gitkeep
```

**Step 3: Verify package resolves**

```bash
swift package resolve
```
Expected: no errors.

**Step 4: Commit**

```bash
git init
git add Package.swift Sources/ Tests/
git commit -m "chore: init Swift package scaffold"
```

---

### Task 2: Configuration & Error types

**Files:**
- Create: `Sources/LostArkAPI/Configuration.swift`
- Create: `Sources/LostArkAPI/Errors/LostArkError.swift`
- Create: `Tests/LostArkAPITests/LostArkErrorTests.swift`

**Step 1: Write failing test**

```swift
// Tests/LostArkAPITests/LostArkErrorTests.swift
import XCTest
@testable import LostArkAPI

final class LostArkErrorTests: XCTestCase {
    func test_rateLimitError_hasResetDate() {
        let reset = Date(timeIntervalSince1970: 1700000000)
        let error = LostArkError.rateLimitExceeded(resetAt: reset)
        guard case .rateLimitExceeded(let r) = error else { return XCTFail() }
        XCTAssertEqual(r, reset)
    }

    func test_httpError_preservesStatusCode() {
        let error = LostArkError.httpError(statusCode: 404, message: "Not found")
        guard case .httpError(let code, _) = error else { return XCTFail() }
        XCTAssertEqual(code, 404)
    }
}
```

**Step 2: Run test — expect compile failure**

```bash
swift test --filter LostArkErrorTests
```

**Step 3: Implement**

```swift
// Sources/LostArkAPI/Errors/LostArkError.swift
import Foundation

public enum LostArkError: Error, Equatable {
    case invalidConfiguration(String)
    case httpError(statusCode: Int, message: String?)
    case rateLimitExceeded(resetAt: Date)
    case decodingError(String)
    case networkError(String)
    case notFound
    case unauthorized

    public static func == (lhs: LostArkError, rhs: LostArkError) -> Bool {
        switch (lhs, rhs) {
        case (.notFound, .notFound), (.unauthorized, .unauthorized): return true
        case (.rateLimitExceeded(let a), .rateLimitExceeded(let b)): return a == b
        case (.httpError(let a, let c), .httpError(let b, let d)): return a == b && c == d
        default: return false
        }
    }
}
```

```swift
// Sources/LostArkAPI/Configuration.swift
import Foundation

public struct LostArkConfiguration {
    public let apiKey: String
    public let baseURL: URL

    public init(apiKey: String, baseURL: URL = URL(string: "https://developer-lostark.game.onstove.com")!) {
        self.apiKey = apiKey
        self.baseURL = baseURL
    }
}
```

**Step 4: Run tests — expect PASS**

```bash
swift test --filter LostArkErrorTests
```

**Step 5: Commit**

```bash
git add Sources/LostArkAPI/Configuration.swift Sources/LostArkAPI/Errors/ Tests/LostArkAPITests/LostArkErrorTests.swift
git commit -m "feat: add Configuration and LostArkError types"
```

---

### Task 3: Core networking — HTTPClient + RateLimitInfo

**Files:**
- Create: `Sources/LostArkAPI/Networking/RateLimitInfo.swift`
- Create: `Sources/LostArkAPI/Networking/Endpoint.swift`
- Create: `Sources/LostArkAPI/Networking/HTTPClient.swift`
- Create: `Tests/LostArkAPITests/Mocks/MockURLSession.swift`
- Create: `Tests/LostArkAPITests/HTTPClientTests.swift`

**Step 1: RateLimitInfo**

```swift
// Sources/LostArkAPI/Networking/RateLimitInfo.swift
import Foundation

public struct RateLimitInfo {
    public let limit: Int
    public let remaining: Int
    public let resetAt: Date

    static func from(headers: [AnyHashable: Any]) -> RateLimitInfo? {
        guard
            let limitStr = headers["X-RateLimit-Limit"] as? String, let limit = Int(limitStr),
            let remainingStr = headers["X-RateLimit-Remaining"] as? String, let remaining = Int(remainingStr),
            let resetStr = headers["X-RateLimit-Reset"] as? String, let resetEpoch = Double(resetStr)
        else { return nil }
        return RateLimitInfo(limit: limit, remaining: remaining, resetAt: Date(timeIntervalSince1970: resetEpoch))
    }
}
```

**Step 2: Endpoint**

```swift
// Sources/LostArkAPI/Networking/Endpoint.swift
import Foundation

enum HTTPMethod: String {
    case GET, POST
}

struct Endpoint {
    let path: String
    let method: HTTPMethod
    let queryItems: [URLQueryItem]?
    let body: (any Encodable)?

    init(path: String, method: HTTPMethod = .GET, queryItems: [URLQueryItem]? = nil, body: (any Encodable)? = nil) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = body
    }

    func urlRequest(configuration: LostArkConfiguration) throws -> URLRequest {
        var components = URLComponents(url: configuration.baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        components.queryItems = queryItems

        guard let url = components.url else {
            throw LostArkError.invalidConfiguration("Could not construct URL for path: \(path)")
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        return request
    }
}
```

**Step 3: MockURLSession + HTTPClient**

```swift
// Tests/LostArkAPITests/Mocks/MockURLSession.swift
import Foundation
@testable import LostArkAPI

final class MockURLSession: URLSessionProtocol {
    var stubbedData: Data = Data()
    var stubbedResponse: URLResponse = HTTPURLResponse()
    var stubbedError: Error?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        if let error = stubbedError { throw error }
        return (stubbedData, stubbedResponse)
    }
}
```

```swift
// Sources/LostArkAPI/Networking/HTTPClient.swift
import Foundation

protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

final class HTTPClient {
    private let session: URLSessionProtocol
    private let configuration: LostArkConfiguration
    private(set) var lastRateLimitInfo: RateLimitInfo?

    init(configuration: LostArkConfiguration, session: URLSessionProtocol = URLSession.shared) {
        self.configuration = configuration
        self.session = session
    }

    func execute<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let request = try endpoint.urlRequest(configuration: configuration)
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LostArkError.networkError("Invalid response type")
        }

        lastRateLimitInfo = RateLimitInfo.from(headers: httpResponse.allHeaderFields)

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw LostArkError.decodingError(error.localizedDescription)
            }
        case 401:
            throw LostArkError.unauthorized
        case 404:
            throw LostArkError.notFound
        case 429:
            let resetAt = lastRateLimitInfo?.resetAt ?? Date().addingTimeInterval(60)
            throw LostArkError.rateLimitExceeded(resetAt: resetAt)
        default:
            let message = String(data: data, encoding: .utf8)
            throw LostArkError.httpError(statusCode: httpResponse.statusCode, message: message)
        }
    }
}
```

**Step 4: Write HTTPClient tests**

```swift
// Tests/LostArkAPITests/HTTPClientTests.swift
import XCTest
@testable import LostArkAPI

final class HTTPClientTests: XCTestCase {
    var client: HTTPClient!
    var mockSession: MockURLSession!
    let config = LostArkConfiguration(apiKey: "test-key")

    override func setUp() {
        mockSession = MockURLSession()
        client = HTTPClient(configuration: config, session: mockSession)
    }

    func test_execute_decodesSuccessResponse() async throws {
        struct Sample: Codable, Equatable { let id: Int }
        let expected = Sample(id: 42)
        mockSession.stubbedData = try JSONEncoder().encode(expected)
        mockSession.stubbedResponse = HTTPURLResponse(url: config.baseURL, statusCode: 200, httpVersion: nil, headerFields: nil)!

        let result: Sample = try await client.execute(Endpoint(path: "/test"))
        XCTAssertEqual(result, expected)
    }

    func test_execute_throws_unauthorized_on_401() async {
        mockSession.stubbedData = Data()
        mockSession.stubbedResponse = HTTPURLResponse(url: config.baseURL, statusCode: 401, httpVersion: nil, headerFields: nil)!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected throw")
        } catch LostArkError.unauthorized { }
        catch { XCTFail("Wrong error: \(error)") }
    }

    func test_execute_throws_notFound_on_404() async {
        mockSession.stubbedData = Data()
        mockSession.stubbedResponse = HTTPURLResponse(url: config.baseURL, statusCode: 404, httpVersion: nil, headerFields: nil)!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected throw")
        } catch LostArkError.notFound { }
        catch { XCTFail("Wrong error: \(error)") }
    }

    func test_execute_throws_rateLimit_on_429() async {
        mockSession.stubbedData = Data()
        let resetEpoch = "1700000000"
        mockSession.stubbedResponse = HTTPURLResponse(
            url: config.baseURL, statusCode: 429, httpVersion: nil,
            headerFields: ["X-RateLimit-Limit": "100", "X-RateLimit-Remaining": "0", "X-RateLimit-Reset": resetEpoch]
        )!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected throw")
        } catch LostArkError.rateLimitExceeded(let date) {
            XCTAssertEqual(date.timeIntervalSince1970, 1_700_000_000, accuracy: 1)
        } catch { XCTFail("Wrong error: \(error)") }
    }
}

// Helper
struct EmptyResponse: Codable {}
```

**Step 5: Run tests — expect PASS**

```bash
swift test --filter HTTPClientTests
```

**Step 6: Commit**

```bash
git add Sources/LostArkAPI/Networking/ Tests/LostArkAPITests/
git commit -m "feat: add HTTPClient with rate-limit and error handling"
```

---

### Task 4: Character models + CharactersAPI

**Files:**
- Create: `Sources/LostArkAPI/Models/Characters/CharacterSummary.swift`
- Create: `Sources/LostArkAPI/Endpoints/CharactersAPI.swift`
- Create: `Tests/LostArkAPITests/Mocks/MockResponses.swift`
- Create: `Tests/LostArkAPITests/CharactersAPITests.swift`

**Step 1: Model**

```swift
// Sources/LostArkAPI/Models/Characters/CharacterSummary.swift
import Foundation

public struct CharacterSummary: Codable, Identifiable, Equatable {
    public var id: String { serverName + characterName }
    public let serverName: String
    public let characterName: String
    public let characterLevel: Int
    public let characterClassName: String
    public let itemAvgLevel: String
    public let itemMaxLevel: String

    enum CodingKeys: String, CodingKey {
        case serverName = "ServerName"
        case characterName = "CharacterName"
        case characterLevel = "CharacterLevel"
        case characterClassName = "CharacterClassName"
        case itemAvgLevel = "ItemAvgLevel"
        case itemMaxLevel = "ItemMaxLevel"
    }
}
```

**Step 2: Endpoint**

```swift
// Sources/LostArkAPI/Endpoints/CharactersAPI.swift
import Foundation

public extension LostArkClient {
    /// Returns all characters on the same account as `characterName`.
    func siblings(of characterName: String) async throws -> [CharacterSummary] {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        let endpoint = Endpoint(path: "/characters/\(encoded)/siblings")
        return try await httpClient.execute(endpoint)
    }
}
```

**Step 3: LostArkClient stub** (needed for extensions to compile)

```swift
// Sources/LostArkAPI/LostArkClient.swift
import Foundation

public final class LostArkClient {
    let httpClient: HTTPClient

    public init(configuration: LostArkConfiguration) {
        self.httpClient = HTTPClient(configuration: configuration)
    }

    // Internal init for testing
    init(httpClient: HTTPClient) {
        self.httpClient = httpClient
    }
}
```

**Step 4: Mock responses**

```swift
// Tests/LostArkAPITests/Mocks/MockResponses.swift
import Foundation

enum MockResponses {
    static let siblings = """
    [
      {
        "ServerName": "루페온",
        "CharacterName": "테스트캐릭",
        "CharacterLevel": 60,
        "CharacterClassName": "워로드",
        "ItemAvgLevel": "1620.00",
        "ItemMaxLevel": "1630.00"
      }
    ]
    """.data(using: .utf8)!
}
```

**Step 5: Test**

```swift
// Tests/LostArkAPITests/CharactersAPITests.swift
import XCTest
@testable import LostArkAPI

final class CharactersAPITests: XCTestCase {
    func test_siblings_returnsCharacters() async throws {
        let mock = MockURLSession()
        mock.stubbedData = MockResponses.siblings
        mock.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200, httpVersion: nil, headerFields: nil
        )!
        let config = LostArkConfiguration(apiKey: "test")
        let httpClient = HTTPClient(configuration: config, session: mock)
        let client = LostArkClient(httpClient: httpClient)

        let result = try await client.siblings(of: "테스트캐릭")
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].characterName, "테스트캐릭")
        XCTAssertEqual(result[0].itemAvgLevel, "1620.00")
    }
}
```

**Step 6: Run tests — expect PASS**

```bash
swift test --filter CharactersAPITests
```

**Step 7: Commit**

```bash
git add Sources/ Tests/
git commit -m "feat: add CharactersAPI siblings endpoint"
```

---

### Task 5: Armory models + ArmoryAPI

**Files:**
- Create: `Sources/LostArkAPI/Models/Armory/*.swift` (all models below)
- Create: `Sources/LostArkAPI/Endpoints/ArmoryAPI.swift`
- Modify: `Tests/LostArkAPITests/Mocks/MockResponses.swift`
- Create: `Tests/LostArkAPITests/ArmoryAPITests.swift`

**Step 1: Core armory models**

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryProfile.swift
import Foundation

public struct ArmoryProfile: Codable {
    public let characterName: String
    public let characterLevel: Int
    public let characterClassName: String
    public let serverName: String
    public let itemAvgLevel: String
    public let itemMaxLevel: String
    public let attackPower: Int?
    public let maxHp: Int?
    public let title: String?
    public let guildName: String?
    public let usingCustomStr: String?

    enum CodingKeys: String, CodingKey {
        case characterName = "CharacterName"
        case characterLevel = "CharacterLevel"
        case characterClassName = "CharacterClassName"
        case serverName = "ServerName"
        case itemAvgLevel = "ItemAvgLevel"
        case itemMaxLevel = "ItemMaxLevel"
        case attackPower = "AttackPower"
        case maxHp = "MaxHp"
        case title = "Title"
        case guildName = "GuildName"
        case usingCustomStr = "UsingCustomStr"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ItemElement.swift
import Foundation

/// Generic item element used across equipment, gems, avatars, etc.
public struct ItemElement: Codable {
    public let type: String?
    public let value: String?

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case value = "Value"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryEquipment.swift
import Foundation

public struct ArmoryEquipment: Codable {
    public let type: String
    public let name: String
    public let icon: String
    public let grade: String
    public let tooltip: String?

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case name = "Name"
        case icon = "Icon"
        case grade = "Grade"
        case tooltip = "Tooltip"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryAvatar.swift
import Foundation

public struct ArmoryAvatar: Codable {
    public let type: String
    public let name: String
    public let icon: String
    public let grade: String
    public let isSet: Bool
    public let isInner: Bool

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case name = "Name"
        case icon = "Icon"
        case grade = "Grade"
        case isSet = "IsSet"
        case isInner = "IsInner"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryCombatSkill.swift
import Foundation

public struct ArmoryCombatSkill: Codable {
    public let name: String
    public let icon: String
    public let level: Int
    public let type: String
    public let tooltip: String?

    enum CodingKeys: String, CodingKey {
        case name = "Name"
        case icon = "Icon"
        case level = "Level"
        case type = "Type"
        case tooltip = "Tooltip"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryEngraving.swift
import Foundation

public struct ArmoryEngraving: Codable {
    public struct Slot: Codable {
        public let slot: Int
        public let name: String
        public let icon: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case slot = "Slot"
            case name = "Name"
            case icon = "Icon"
            case tooltip = "Tooltip"
        }
    }

    public struct Effect: Codable {
        public let name: String
        public let description: String

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case description = "Description"
        }
    }

    public let engravings: [Slot]?
    public let effects: [Effect]?

    enum CodingKeys: String, CodingKey {
        case engravings = "Engravings"
        case effects = "Effects"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryCard.swift
import Foundation

public struct ArmoryCard: Codable {
    public struct CardEffect: Codable {
        public let index: Int
        public let cardSlots: [Int]
        public let items: [CardEffectItem]

        enum CodingKeys: String, CodingKey {
            case index = "Index"
            case cardSlots = "CardSlots"
            case items = "Items"
        }
    }

    public struct CardEffectItem: Codable {
        public let name: String
        public let description: String

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case description = "Description"
        }
    }

    public struct Card: Codable {
        public let slot: Int
        public let name: String
        public let icon: String
        public let awakeCount: Int
        public let awakeTotal: Int
        public let grade: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case slot = "Slot"
            case name = "Name"
            case icon = "Icon"
            case awakeCount = "AwakeCount"
            case awakeTotal = "AwakeTotal"
            case grade = "Grade"
            case tooltip = "Tooltip"
        }
    }

    public let cards: [Card]?
    public let effects: [CardEffect]?

    enum CodingKeys: String, CodingKey {
        case cards = "Cards"
        case effects = "Effects"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryGem.swift
import Foundation

public struct ArmoryGem: Codable {
    public struct Gem: Codable {
        public let slot: Int
        public let name: String
        public let icon: String
        public let level: Int
        public let grade: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case slot = "Slot"
            case name = "Name"
            case icon = "Icon"
            case level = "Level"
            case grade = "Grade"
            case tooltip = "Tooltip"
        }
    }

    public struct GemEffect: Codable {
        public let gemSlot: Int
        public let name: String
        public let description: String
        public let icon: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case gemSlot = "GemSlot"
            case name = "Name"
            case description = "Description"
            case icon = "Icon"
            case tooltip = "Tooltip"
        }
    }

    public let gems: [Gem]?
    public let effects: [GemEffect]?

    enum CodingKeys: String, CodingKey {
        case gems = "Gems"
        case effects = "Effects"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryColosseum.swift
import Foundation

public struct ArmoryColosseum: Codable {
    public struct Rank: Codable {
        public let rankName: String
        public let rankIcon: String
        public let rankLastMmr: Int

        enum CodingKeys: String, CodingKey {
            case rankName = "RankName"
            case rankIcon = "RankIcon"
            case rankLastMmr = "RankLastMmr"
        }
    }

    public struct SeasonInfo: Codable {
        public let seasonName: String
        public let victoryPoint: Int
        public let defeatPoint: Int
        public let drawPoint: Int

        enum CodingKeys: String, CodingKey {
            case seasonName = "SeasonName"
            case victoryPoint = "VictoryPoint"
            case defeatPoint = "DefeatPoint"
            case drawPoint = "DrawPoint"
        }
    }

    public let seasonInfo: SeasonInfo?
    public let rank: Rank?
    public let preRank: Rank?

    enum CodingKeys: String, CodingKey {
        case seasonInfo = "SeasonInfo"
        case rank = "Rank"
        case preRank = "PreRank"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryCollectible.swift
import Foundation

public struct ArmoryCollectible: Codable {
    public struct CollectiblePoint: Codable {
        public let pointName: String
        public let maxPoint: Int
        public let point: Int

        enum CodingKeys: String, CodingKey {
            case pointName = "PointName"
            case maxPoint = "MaxPoint"
            case point = "Point"
        }
    }

    public let type: String
    public let icon: String
    public let point: Int
    public let maxPoint: Int
    public let collectiblePoints: [CollectiblePoint]

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case icon = "Icon"
        case point = "Point"
        case maxPoint = "MaxPoint"
        case collectiblePoints = "CollectiblePoints"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArkPassive.swift
import Foundation

public struct ArkPassive: Codable {
    public struct PassivePoint: Codable {
        public let name: String
        public let value: Int

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case value = "Value"
        }
    }

    public struct Evolution: Codable {
        public let name: String
        public let icon: String
        public let description: String
        public let grade: String
        public let level: Int

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case icon = "Icon"
            case description = "Description"
            case grade = "Grade"
            case level = "Level"
        }
    }

    public let isElected: Bool
    public let points: [PassivePoint]?
    public let evolutions: [Evolution]?
    public let engravings: [Evolution]?

    enum CodingKeys: String, CodingKey {
        case isElected = "IsElected"
        case points = "Points"
        case evolutions = "Evolutions"
        case engravings = "Engravings"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Armory/ArmoryCharacter.swift
import Foundation

/// Aggregate response from GET /armories/characters/{name}
public struct ArmoryCharacter: Codable {
    public let armoryProfile: ArmoryProfile?
    public let armoryEquipment: [ArmoryEquipment]?
    public let armoryAvatars: [ArmoryAvatar]?
    public let armorySkills: [ArmoryCombatSkill]?
    public let armoryEngraving: ArmoryEngraving?
    public let armoryCard: ArmoryCard?
    public let armoryGem: ArmoryGem?
    public let colosseumInfo: ArmoryColosseum?
    public let collectibles: [ArmoryCollectible]?
    public let arkPassive: ArkPassive?

    enum CodingKeys: String, CodingKey {
        case armoryProfile = "ArmoryProfile"
        case armoryEquipment = "ArmoryEquipment"
        case armoryAvatars = "ArmoryAvatars"
        case armorySkills = "ArmorySkills"
        case armoryEngraving = "ArmoryEngraving"
        case armoryCard = "ArmoryCard"
        case armoryGem = "ArmoryGem"
        case colosseumInfo = "ColosseumInfo"
        case collectibles = "Collectibles"
        case arkPassive = "ArkPassive"
    }
}
```

**Step 2: ArmoryAPI endpoints**

```swift
// Sources/LostArkAPI/Endpoints/ArmoryAPI.swift
import Foundation

public extension LostArkClient {
    /// Full armory for a character (all data in one call).
    func armory(for characterName: String) async throws -> ArmoryCharacter {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)"))
    }

    func armoryProfile(for characterName: String) async throws -> ArmoryProfile {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/profiles"))
    }

    func armoryEquipment(for characterName: String) async throws -> [ArmoryEquipment] {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/equipment"))
    }

    func armoryAvatars(for characterName: String) async throws -> [ArmoryAvatar] {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/avatars"))
    }

    func armoryCombatSkills(for characterName: String) async throws -> [ArmoryCombatSkill] {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/combat-skills"))
    }

    func armoryEngravings(for characterName: String) async throws -> ArmoryEngraving {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/engravings"))
    }

    func armoryCards(for characterName: String) async throws -> ArmoryCard {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/cards"))
    }

    func armoryGems(for characterName: String) async throws -> ArmoryGem {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/gems"))
    }

    func armoryColosseum(for characterName: String) async throws -> ArmoryColosseum {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/colosseums"))
    }

    func armoryCollectibles(for characterName: String) async throws -> [ArmoryCollectible] {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/collectibles"))
    }

    func arkPassive(for characterName: String) async throws -> ArkPassive {
        let encoded = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/arkpassive"))
    }
}
```

**Step 3: Test (profile + full armory)**

```swift
// Tests/LostArkAPITests/ArmoryAPITests.swift
import XCTest
@testable import LostArkAPI

final class ArmoryAPITests: XCTestCase {
    var client: LostArkClient!
    var mock: MockURLSession!

    override func setUp() {
        mock = MockURLSession()
        let config = LostArkConfiguration(apiKey: "test")
        client = LostArkClient(httpClient: HTTPClient(configuration: config, session: mock))
    }

    func test_armoryProfile_decodesCharacterName() async throws {
        let json = """
        {
          "CharacterName": "홍길동",
          "CharacterLevel": 60,
          "CharacterClassName": "워로드",
          "ServerName": "루페온",
          "ItemAvgLevel": "1640.00",
          "ItemMaxLevel": "1650.00"
        }
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200, httpVersion: nil, headerFields: nil
        )!

        let profile = try await client.armoryProfile(for: "홍길동")
        XCTAssertEqual(profile.characterName, "홍길동")
        XCTAssertEqual(profile.characterLevel, 60)
    }

    func test_armoryEquipment_decodesArray() async throws {
        let json = """
        [{"Type":"무기","Name":"태양의검","Icon":"icon.png","Grade":"고대"}]
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200, httpVersion: nil, headerFields: nil
        )!

        let equipment = try await client.armoryEquipment(for: "홍길동")
        XCTAssertEqual(equipment.count, 1)
        XCTAssertEqual(equipment[0].grade, "고대")
    }
}
```

**Step 4: Run tests — expect PASS**

```bash
swift test --filter ArmoryAPITests
```

**Step 5: Commit**

```bash
git add Sources/ Tests/
git commit -m "feat: add Armory models and ArmoryAPI endpoints"
```

---

### Task 6: Market models + MarketAPI

**Files:**
- Create: `Sources/LostArkAPI/Models/Market/MarketOptions.swift`
- Create: `Sources/LostArkAPI/Models/Market/MarketItem.swift`
- Create: `Sources/LostArkAPI/Models/Market/MarketSearchRequest.swift`
- Create: `Sources/LostArkAPI/Endpoints/MarketAPI.swift`
- Create: `Tests/LostArkAPITests/MarketAPITests.swift`

**Step 1: Models**

```swift
// Sources/LostArkAPI/Models/Market/MarketOptions.swift
import Foundation

public struct MarketOptions: Codable {
    public struct Category: Codable {
        public let subs: [Sub]?

        public struct Sub: Codable {
            public let code: Int
            public let codeName: String

            enum CodingKeys: String, CodingKey {
                case code = "Code"
                case codeName = "CodeName"
            }
        }

        enum CodingKeys: String, CodingKey {
            case subs = "Subs"
        }
    }

    public let categories: [Category]?
    public let itemGrades: [String]?
    public let itemTiers: [Int]?
    public let classes: [String]?

    enum CodingKeys: String, CodingKey {
        case categories = "Categories"
        case itemGrades = "ItemGrades"
        case itemTiers = "ItemTiers"
        case classes = "Classes"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Market/MarketItem.swift
import Foundation

public struct MarketItemPage: Codable {
    public let pageNo: Int
    public let pageSize: Int
    public let totalCount: Int
    public let items: [MarketItem]?

    enum CodingKeys: String, CodingKey {
        case pageNo = "PageNo"
        case pageSize = "PageSize"
        case totalCount = "TotalCount"
        case items = "Items"
    }
}

public struct MarketItem: Codable, Identifiable {
    public let id: Int
    public let name: String
    public let grade: String
    public let icon: String
    public let bundleCount: Int
    public let tradeRemainCount: Int?
    public let yesterdayAvgPrice: Double
    public let recentPrice: Int
    public let currentMinPrice: Int

    enum CodingKeys: String, CodingKey {
        case id = "Id"
        case name = "Name"
        case grade = "Grade"
        case icon = "Icon"
        case bundleCount = "BundleCount"
        case tradeRemainCount = "TradeRemainCount"
        case yesterdayAvgPrice = "YDayAvgPrice"
        case recentPrice = "RecentPrice"
        case currentMinPrice = "CurrentMinPrice"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Market/MarketSearchRequest.swift
import Foundation

public struct MarketSearchRequest: Encodable {
    public enum SortField: String, Encodable {
        case grade = "GRADE"
        case yesterdayAvgPrice = "YDAY_AVG_PRICE"
        case recentPrice = "RECENT_PRICE"
        case currentMinPrice = "CURRENT_MIN_PRICE"
    }

    public enum SortCondition: String, Encodable {
        case asc = "ASC"
        case desc = "DESC"
    }

    public let sort: SortField
    public let categoryCode: Int?
    public let itemTier: Int?
    public let itemGrade: String?
    public let itemName: String?
    public let characterClass: String?
    public let pageNo: Int
    public let sortCondition: SortCondition

    public init(
        sort: SortField = .currentMinPrice,
        categoryCode: Int? = nil,
        itemTier: Int? = nil,
        itemGrade: String? = nil,
        itemName: String? = nil,
        characterClass: String? = nil,
        pageNo: Int = 1,
        sortCondition: SortCondition = .desc
    ) {
        self.sort = sort
        self.categoryCode = categoryCode
        self.itemTier = itemTier
        self.itemGrade = itemGrade
        self.itemName = itemName
        self.characterClass = characterClass
        self.pageNo = pageNo
        self.sortCondition = sortCondition
    }

    enum CodingKeys: String, CodingKey {
        case sort = "Sort"
        case categoryCode = "CategoryCode"
        case itemTier = "ItemTier"
        case itemGrade = "ItemGrade"
        case itemName = "ItemName"
        case characterClass = "CharacterClass"
        case pageNo = "PageNo"
        case sortCondition = "SortCondition"
    }
}

public struct MarketTradeRequest: Encodable {
    public let sort: MarketSearchRequest.SortField
    public let categoryCode: Int?
    public let itemTier: Int?
    public let itemGrade: String?
    public let itemName: String?
    public let characterClass: String?
    public let pageNo: Int
    public let sortCondition: MarketSearchRequest.SortCondition

    public init(
        sort: MarketSearchRequest.SortField = .recentPrice,
        categoryCode: Int? = nil,
        itemTier: Int? = nil,
        itemGrade: String? = nil,
        itemName: String? = nil,
        characterClass: String? = nil,
        pageNo: Int = 1,
        sortCondition: MarketSearchRequest.SortCondition = .desc
    ) {
        self.sort = sort
        self.categoryCode = categoryCode
        self.itemTier = itemTier
        self.itemGrade = itemGrade
        self.itemName = itemName
        self.characterClass = characterClass
        self.pageNo = pageNo
        self.sortCondition = sortCondition
    }

    enum CodingKeys: String, CodingKey {
        case sort = "Sort"
        case categoryCode = "CategoryCode"
        case itemTier = "ItemTier"
        case itemGrade = "ItemGrade"
        case itemName = "ItemName"
        case characterClass = "CharacterClass"
        case pageNo = "PageNo"
        case sortCondition = "SortCondition"
    }
}
```

**Step 2: MarketAPI**

```swift
// Sources/LostArkAPI/Endpoints/MarketAPI.swift
import Foundation

public extension LostArkClient {
    func marketOptions() async throws -> MarketOptions {
        return try await httpClient.execute(Endpoint(path: "/markets/options"))
    }

    func marketItemHistory(itemId: Int) async throws -> [MarketItem] {
        return try await httpClient.execute(Endpoint(path: "/markets/items/\(itemId)"))
    }

    func searchMarket(_ request: MarketSearchRequest) async throws -> MarketItemPage {
        return try await httpClient.execute(Endpoint(path: "/markets/items", method: .POST, body: request))
    }

    func recentTrades(_ request: MarketTradeRequest) async throws -> MarketItemPage {
        return try await httpClient.execute(Endpoint(path: "/markets/trades", method: .POST, body: request))
    }
}
```

**Step 3: Tests**

```swift
// Tests/LostArkAPITests/MarketAPITests.swift
import XCTest
@testable import LostArkAPI

final class MarketAPITests: XCTestCase {
    var client: LostArkClient!
    var mock: MockURLSession!

    override func setUp() {
        mock = MockURLSession()
        let config = LostArkConfiguration(apiKey: "test")
        client = LostArkClient(httpClient: HTTPClient(configuration: config, session: mock))
    }

    func makeResponse(statusCode: Int = 200) -> URLResponse {
        HTTPURLResponse(url: URL(string: "https://developer-lostark.game.onstove.com")!, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
    }

    func test_searchMarket_decodesItemPage() async throws {
        let json = """
        {"PageNo":1,"PageSize":10,"TotalCount":1,"Items":[{"Id":66102504,"Name":"명예의 파편 주머니(소)","Grade":"일반","Icon":"icon.png","BundleCount":500,"YDayAvgPrice":0.5,"RecentPrice":1,"CurrentMinPrice":1}]}
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let page = try await client.searchMarket(MarketSearchRequest(itemName: "명예의 파편"))
        XCTAssertEqual(page.totalCount, 1)
        XCTAssertEqual(page.items?.first?.name, "명예의 파편 주머니(소)")
    }

    func test_marketOptions_decodes() async throws {
        let json = """{"Categories":[],"ItemGrades":["일반","고급"],"ItemTiers":[3,4],"Classes":[]}""".data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let options = try await client.marketOptions()
        XCTAssertEqual(options.itemGrades, ["일반", "고급"])
    }
}
```

**Step 4: Run — expect PASS**

```bash
swift test --filter MarketAPITests
```

**Step 5: Commit**

```bash
git add Sources/ Tests/
git commit -m "feat: add Market models and MarketAPI endpoints"
```

---

### Task 7: Auction models + AuctionAPI

**Files:**
- Create: `Sources/LostArkAPI/Models/Auction/AuctionOptions.swift`
- Create: `Sources/LostArkAPI/Models/Auction/AuctionItem.swift`
- Create: `Sources/LostArkAPI/Models/Auction/AuctionSearchRequest.swift`
- Create: `Sources/LostArkAPI/Endpoints/AuctionAPI.swift`
- Create: `Tests/LostArkAPITests/AuctionAPITests.swift`

**Step 1: Models**

```swift
// Sources/LostArkAPI/Models/Auction/AuctionOptions.swift
import Foundation

public struct AuctionOptions: Codable {
    public struct OptionGroup: Codable {
        public let type: String
        public let options: [OptionItem]

        public struct OptionItem: Codable {
            public let tripodIndex: Int?
            public let tripodName: String?
            public let name: String
            public let class_: String?

            enum CodingKeys: String, CodingKey {
                case tripodIndex = "TripodIndex"
                case tripodName = "TripodName"
                case name = "Name"
                case class_ = "Class"
            }
        }

        enum CodingKeys: String, CodingKey {
            case type = "Type"
            case options = "Options"
        }
    }

    public let maxItemLevel: Int?
    public let itemGrades: [String]?
    public let itemTiers: [Int]?
    public let classes: [String]?
    public let skillOptions: [OptionGroup]?
    public let etcOptions: [OptionGroup]?

    enum CodingKeys: String, CodingKey {
        case maxItemLevel = "MaxItemLevel"
        case itemGrades = "ItemGrades"
        case itemTiers = "ItemTiers"
        case classes = "Classes"
        case skillOptions = "SkillOptions"
        case etcOptions = "EtcOptions"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Auction/AuctionItem.swift
import Foundation

public struct AuctionItemPage: Codable {
    public let pageNo: Int
    public let pageSize: Int
    public let totalCount: Int
    public let items: [AuctionItem]?

    enum CodingKeys: String, CodingKey {
        case pageNo = "PageNo"
        case pageSize = "PageSize"
        case totalCount = "TotalCount"
        case items = "Items"
    }
}

public struct AuctionItem: Codable, Identifiable {
    public let name: String
    public let grade: String
    public let tier: Int
    public let level: Int?
    public let icon: String
    public let auctionInfo: AuctionInfo
    public let options: [ItemOption]?

    public var id: String { name + String(auctionInfo.startPrice) }

    public struct AuctionInfo: Codable {
        public let startPrice: Int
        public let buyPrice: Int?
        public let bidPrice: Int
        public let endDate: String
        public let bidCount: Int
        public let bidStartPrice: Int
        public let isRingSelling: Bool

        enum CodingKeys: String, CodingKey {
            case startPrice = "StartPrice"
            case buyPrice = "BuyPrice"
            case bidPrice = "BidPrice"
            case endDate = "EndDate"
            case bidCount = "BidCount"
            case bidStartPrice = "BidStartPrice"
            case isRingSelling = "IsRingSelling"
        }
    }

    public struct ItemOption: Codable {
        public let type: String
        public let optionName: String
        public let optionNameTripod: String?
        public let value: Double
        public let isPenalty: Bool
        public let className: String?

        enum CodingKeys: String, CodingKey {
            case type = "Type"
            case optionName = "OptionName"
            case optionNameTripod = "OptionNameTripod"
            case value = "Value"
            case isPenalty = "IsPenalty"
            case className = "ClassName"
        }
    }

    enum CodingKeys: String, CodingKey {
        case name = "Name"
        case grade = "Grade"
        case tier = "Tier"
        case level = "Level"
        case icon = "Icon"
        case auctionInfo = "AuctionInfo"
        case options = "Options"
    }
}
```

```swift
// Sources/LostArkAPI/Models/Auction/AuctionSearchRequest.swift
import Foundation

public struct AuctionSearchRequest: Encodable {
    public enum SortField: String, Encodable {
        case bidStartPrice = "BIDSTART_PRICE"
        case buyPrice = "BUY_PRICE"
        case expireDate = "EXPIREDATE"
        case itemGrade = "ITEM_GRADE"
        case itemLevel = "ITEM_LEVEL"
        case itemQuality = "ITEM_QUALITY"
    }

    public struct SkillOption: Encodable {
        public let firstOption: Int
        public let secondOption: Int
        public let minValue: Int
        public let maxValue: Int

        public init(firstOption: Int, secondOption: Int, minValue: Int = 0, maxValue: Int = 0) {
            self.firstOption = firstOption
            self.secondOption = secondOption
            self.minValue = minValue
            self.maxValue = maxValue
        }

        enum CodingKeys: String, CodingKey {
            case firstOption = "FirstOption"
            case secondOption = "SecondOption"
            case minValue = "MinValue"
            case maxValue = "MaxValue"
        }
    }

    public let itemLevelMin: Int
    public let itemLevelMax: Int
    public let itemGradeQuality: Int?
    public let skillOptions: [SkillOption]?
    public let etcOptions: [SkillOption]?
    public let sort: SortField
    public let categoryCode: Int?
    public let characterClass: String?
    public let itemTier: Int?
    public let itemGrade: String?
    public let itemName: String?
    public let pageNo: Int
    public let sortCondition: MarketSearchRequest.SortCondition

    public init(
        itemLevelMin: Int = 0,
        itemLevelMax: Int = 0,
        itemGradeQuality: Int? = nil,
        skillOptions: [SkillOption]? = nil,
        etcOptions: [SkillOption]? = nil,
        sort: SortField = .buyPrice,
        categoryCode: Int? = nil,
        characterClass: String? = nil,
        itemTier: Int? = nil,
        itemGrade: String? = nil,
        itemName: String? = nil,
        pageNo: Int = 1,
        sortCondition: MarketSearchRequest.SortCondition = .asc
    ) {
        self.itemLevelMin = itemLevelMin
        self.itemLevelMax = itemLevelMax
        self.itemGradeQuality = itemGradeQuality
        self.skillOptions = skillOptions
        self.etcOptions = etcOptions
        self.sort = sort
        self.categoryCode = categoryCode
        self.characterClass = characterClass
        self.itemTier = itemTier
        self.itemGrade = itemGrade
        self.itemName = itemName
        self.pageNo = pageNo
        self.sortCondition = sortCondition
    }

    enum CodingKeys: String, CodingKey {
        case itemLevelMin = "ItemLevelMin"
        case itemLevelMax = "ItemLevelMax"
        case itemGradeQuality = "ItemGradeQuality"
        case skillOptions = "SkillOptions"
        case etcOptions = "EtcOptions"
        case sort = "Sort"
        case categoryCode = "CategoryCode"
        case characterClass = "CharacterClass"
        case itemTier = "ItemTier"
        case itemGrade = "ItemGrade"
        case itemName = "ItemName"
        case pageNo = "PageNo"
        case sortCondition = "SortCondition"
    }
}
```

**Step 2: AuctionAPI**

```swift
// Sources/LostArkAPI/Endpoints/AuctionAPI.swift
import Foundation

public extension LostArkClient {
    func auctionOptions() async throws -> AuctionOptions {
        return try await httpClient.execute(Endpoint(path: "/auctions/options"))
    }

    func searchAuctions(_ request: AuctionSearchRequest) async throws -> AuctionItemPage {
        return try await httpClient.execute(Endpoint(path: "/auctions/items", method: .POST, body: request))
    }
}
```

**Step 3: Tests**

```swift
// Tests/LostArkAPITests/AuctionAPITests.swift
import XCTest
@testable import LostArkAPI

final class AuctionAPITests: XCTestCase {
    var client: LostArkClient!
    var mock: MockURLSession!

    override func setUp() {
        mock = MockURLSession()
        let config = LostArkConfiguration(apiKey: "test")
        client = LostArkClient(httpClient: HTTPClient(configuration: config, session: mock))
    }

    func makeResponse(statusCode: Int = 200) -> URLResponse {
        HTTPURLResponse(url: URL(string: "https://developer-lostark.game.onstove.com")!, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
    }

    func test_searchAuctions_decodesPage() async throws {
        let json = """
        {
          "PageNo":1,"PageSize":10,"TotalCount":1,
          "Items":[{
            "Name":"유물 목걸이","Grade":"유물","Tier":3,"Icon":"icon.png",
            "AuctionInfo":{"StartPrice":1000,"BuyPrice":5000,"BidPrice":1000,"EndDate":"2026-04-01T00:00:00","BidCount":0,"BidStartPrice":1000,"IsRingSelling":false}
          }]
        }
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let page = try await client.searchAuctions(AuctionSearchRequest(itemGrade: "유물"))
        XCTAssertEqual(page.items?.first?.name, "유물 목걸이")
        XCTAssertEqual(page.items?.first?.auctionInfo.buyPrice, 5000)
    }
}
```

**Step 4: Run — expect PASS**

```bash
swift test --filter AuctionAPITests
```

**Step 5: Commit**

```bash
git add Sources/ Tests/
git commit -m "feat: add Auction models and AuctionAPI endpoints"
```

---

### Task 8: GameContents models + GameContentsAPI

**Files:**
- Create: `Sources/LostArkAPI/Models/GameContents/CalendarEvent.swift`
- Create: `Sources/LostArkAPI/Endpoints/GameContentsAPI.swift`
- Create: `Tests/LostArkAPITests/GameContentsAPITests.swift`

**Step 1: Model**

```swift
// Sources/LostArkAPI/Models/GameContents/CalendarEvent.swift
import Foundation

public struct CalendarEvent: Codable, Identifiable {
    public var id: String { categoryName + contentsName }
    public let categoryName: String
    public let contentsName: String
    public let contentsIcon: String
    public let minItemLevel: Int
    public let startTimes: [String]?
    public let location: String?
    public let rewardItems: [RewardItem]?

    public struct RewardItem: Codable {
        public let name: String
        public let icon: String
        public let grade: String
        public let startTimes: [String]?

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case icon = "Icon"
            case grade = "Grade"
            case startTimes = "StartTimes"
        }
    }

    enum CodingKeys: String, CodingKey {
        case categoryName = "CategoryName"
        case contentsName = "ContentsName"
        case contentsIcon = "ContentsIcon"
        case minItemLevel = "MinItemLevel"
        case startTimes = "StartTimes"
        case location = "Location"
        case rewardItems = "RewardItems"
    }
}
```

**Step 2: Endpoint**

```swift
// Sources/LostArkAPI/Endpoints/GameContentsAPI.swift
import Foundation

public extension LostArkClient {
    func calendar() async throws -> [CalendarEvent] {
        return try await httpClient.execute(Endpoint(path: "/gamecontents/calendar"))
    }
}
```

**Step 3: Tests**

```swift
// Tests/LostArkAPITests/GameContentsAPITests.swift
import XCTest
@testable import LostArkAPI

final class GameContentsAPITests: XCTestCase {
    func test_calendar_decodesEvents() async throws {
        let json = """
        [{"CategoryName":"군단장 레이드","ContentsName":"발탄","ContentsIcon":"icon.png","MinItemLevel":1415,"StartTimes":["2026-04-01T00:00:00"],"Location":"발탄 영역","RewardItems":[{"Name":"가디언의 숨결","Icon":"item.png","Grade":"일반"}]}]
        """.data(using: .utf8)!
        let mock = MockURLSession()
        mock.stubbedData = json
        mock.stubbedResponse = HTTPURLResponse(url: URL(string: "https://developer-lostark.game.onstove.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        let client = LostArkClient(httpClient: HTTPClient(configuration: LostArkConfiguration(apiKey: "test"), session: mock))

        let events = try await client.calendar()
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].contentsName, "발탄")
        XCTAssertEqual(events[0].minItemLevel, 1415)
    }
}
```

**Step 4: Run — expect PASS**

```bash
swift test --filter GameContentsAPITests
```

**Step 5: Commit**

```bash
git add Sources/ Tests/
git commit -m "feat: add GameContents calendar endpoint"
```

---

### Task 9: News models + NewsAPI

**Files:**
- Create: `Sources/LostArkAPI/Models/News/Notice.swift`
- Create: `Sources/LostArkAPI/Models/News/Event.swift`
- Create: `Sources/LostArkAPI/Models/News/Alarm.swift`
- Create: `Sources/LostArkAPI/Endpoints/NewsAPI.swift`
- Create: `Tests/LostArkAPITests/NewsAPITests.swift`

**Step 1: Models**

```swift
// Sources/LostArkAPI/Models/News/Notice.swift
import Foundation

public struct Notice: Codable, Identifiable {
    public let id: Int
    public let title: String
    public let url: String
    public let date: String
    public let type: String

    enum CodingKeys: String, CodingKey {
        case id = "NoticeId"
        case title = "Title"
        case url = "Link"
        case date = "Date"
        case type = "Type"
    }
}
```

```swift
// Sources/LostArkAPI/Models/News/Event.swift
import Foundation

public struct NewsEvent: Codable, Identifiable {
    public let id: Int
    public let title: String
    public let thumbnail: String
    public let startDate: String
    public let endDate: String
    public let rewardDate: String?
    public let url: String

    enum CodingKeys: String, CodingKey {
        case id = "EventId"
        case title = "Title"
        case thumbnail = "Thumbnail"
        case startDate = "StartDate"
        case endDate = "EndDate"
        case rewardDate = "RewardDate"
        case url = "Link"
    }
}
```

```swift
// Sources/LostArkAPI/Models/News/Alarm.swift
import Foundation

public struct Alarm: Codable, Identifiable {
    public let id: Int
    public let title: String
    public let date: String
    public let isPolling: Bool

    enum CodingKeys: String, CodingKey {
        case id = "AlarmId"
        case title = "Title"
        case date = "Date"
        case isPolling = "IsPolling"
    }
}
```

**Step 2: NewsAPI**

```swift
// Sources/LostArkAPI/Endpoints/NewsAPI.swift
import Foundation

public extension LostArkClient {
    func notices(searchText: String? = nil, type: String? = nil) async throws -> [Notice] {
        var queryItems: [URLQueryItem] = []
        if let searchText { queryItems.append(URLQueryItem(name: "searchText", value: searchText)) }
        if let type { queryItems.append(URLQueryItem(name: "type", value: type)) }
        return try await httpClient.execute(Endpoint(path: "/news/notices", queryItems: queryItems.isEmpty ? nil : queryItems))
    }

    func events() async throws -> [NewsEvent] {
        return try await httpClient.execute(Endpoint(path: "/news/events"))
    }

    func alarms() async throws -> [Alarm] {
        return try await httpClient.execute(Endpoint(path: "/news/alarms"))
    }
}
```

**Step 3: Tests**

```swift
// Tests/LostArkAPITests/NewsAPITests.swift
import XCTest
@testable import LostArkAPI

final class NewsAPITests: XCTestCase {
    var client: LostArkClient!
    var mock: MockURLSession!

    override func setUp() {
        mock = MockURLSession()
        client = LostArkClient(httpClient: HTTPClient(configuration: LostArkConfiguration(apiKey: "test"), session: mock))
    }

    func makeResponse() -> URLResponse {
        HTTPURLResponse(url: URL(string: "https://developer-lostark.game.onstove.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!
    }

    func test_notices_decodesArray() async throws {
        let json = """[{"NoticeId":1,"Title":"점검 공지","Link":"https://example.com","Date":"2026-03-31","Type":"점검"}]""".data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let notices = try await client.notices()
        XCTAssertEqual(notices.count, 1)
        XCTAssertEqual(notices[0].type, "점검")
    }

    func test_events_decodes() async throws {
        let json = """[{"EventId":10,"Title":"봄 이벤트","Thumbnail":"thumb.png","StartDate":"2026-03-01","EndDate":"2026-04-30","Link":"https://example.com"}]""".data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let events = try await client.events()
        XCTAssertEqual(events[0].title, "봄 이벤트")
    }
}
```

**Step 4: Run — expect PASS**

```bash
swift test --filter NewsAPITests
```

**Step 5: Commit**

```bash
git add Sources/ Tests/
git commit -m "feat: add News models and NewsAPI endpoints"
```

---

### Task 10: Public API surface — re-export + README

**Files:**
- Create: `Sources/LostArkAPI/LostArkAPI.swift` (convenience re-export)
- Create: `README.md`

**Step 1: Convenience umbrella**

```swift
// Sources/LostArkAPI/LostArkAPI.swift
// Re-exports nothing new — all public types are already in LostArkAPI module.
// This file is the suggested entry-point reference in documentation.
```

**Step 2: README**

````markdown
# LostArkAPI

Swift Package SDK for the [Lost Ark OpenAPI](https://developer-lostark.game.onstove.com).

## Requirements

- iOS 16+ / macOS 13+
- Swift 5.9+
- Xcode 15+

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/<org>/lostark-openapi-ios.git", from: "1.0.0")
]
```

## Usage

```swift
import LostArkAPI

let client = LostArkClient(configuration: .init(apiKey: "YOUR_API_KEY"))

// Characters
let siblings = try await client.siblings(of: "캐릭터이름")

// Full armory
let armory = try await client.armory(for: "캐릭터이름")

// Market search
let page = try await client.searchMarket(.init(itemName: "명예의 파편"))

// Auction search
let auctions = try await client.searchAuctions(.init(itemGrade: "유물"))

// Calendar
let events = try await client.calendar()

// News
let notices = try await client.notices(type: "점검")
```

## Error Handling

```swift
do {
    let profile = try await client.armoryProfile(for: "캐릭터이름")
} catch LostArkError.notFound {
    print("Character not found")
} catch LostArkError.rateLimitExceeded(let resetAt) {
    print("Rate limited. Retry after \(resetAt)")
} catch LostArkError.unauthorized {
    print("Invalid API key")
}
```

## Rate Limits

The SDK exposes rate-limit headers via `client.httpClient.lastRateLimitInfo`:

```swift
if let info = client.httpClient.lastRateLimitInfo {
    print("Remaining: \(info.remaining)/\(info.limit), resets at \(info.resetAt)")
}
```
````

**Step 3: Final test run**

```bash
swift test
```
Expected: all tests PASS.

**Step 4: Commit**

```bash
git add README.md Sources/LostArkAPI/LostArkAPI.swift
git commit -m "docs: add README and public API surface"
```

---

### Task 11: Version tag

**Step 1: Create initial release branch and tag**

```bash
git checkout -b 1.0.0
git tag 1.0.0
```

**Step 2: Verify package is importable**

```bash
swift build
```
Expected: Build complete.

**Step 3: Commit bump**

```bash
git commit --allow-empty -m "bump: release 1.0.0"
```
