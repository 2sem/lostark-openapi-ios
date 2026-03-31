import Foundation
import XCTest
@testable import LostArkAPI

final class CharactersAPITests: XCTestCase {
    private var client: LostArkClient!
    private var mockSession: MockURLSession!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()

        let configuration = LostArkConfiguration(apiKey: "test-key")
        let httpClient = HTTPClient(configuration: configuration, session: mockSession)
        client = LostArkClient(httpClient: httpClient)
    }

    func test_siblings_returnsDecodedCharacterSummary() async throws {
        mockSession.stubbedData = MockResponses.siblings
        mockSession.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!

        let result = try await client.siblings(of: "테스트캐릭")

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0], CharacterSummary(
            serverName: "루페온",
            characterName: "테스트캐릭",
            characterLevel: 60,
            characterClassName: "워로드",
            itemAvgLevel: "1620.00",
            itemMaxLevel: "1630.00"
        ))
        XCTAssertEqual(result[0].id, "루페온테스트캐릭")
    }

    func test_siblings_decodesWhenItemMaxLevelIsMissing() async throws {
        mockSession.stubbedData = """
        [
          {
            "ServerName": "루페온",
            "CharacterName": "테스트캐릭",
            "CharacterLevel": 60,
            "CharacterClassName": "워로드",
            "ItemAvgLevel": "1620.00"
          }
        ]
        """.data(using: .utf8)!
        mockSession.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!

        let result = try await client.siblings(of: "테스트캐릭")

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].itemMaxLevel, "")
    }
}
