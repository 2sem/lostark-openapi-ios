import Foundation
import XCTest
@testable import LostArkAPI

final class ArmoryAPITests: XCTestCase {
    private var client: LostArkClient!
    private var mockSession: MockURLSession!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()

        let configuration = LostArkConfiguration(apiKey: "test-key")
        let httpClient = HTTPClient(configuration: configuration, session: mockSession)
        client = LostArkClient(httpClient: httpClient)
    }

    func test_armoryProfile_decodesCharacterNameAndLevel() async throws {
        mockSession.stubbedData = """
        {
          "CharacterName": "홍길동",
          "CharacterLevel": 60,
          "CharacterClassName": "워로드",
          "ServerName": "루페온",
          "ItemAvgLevel": "1640.00",
          "ItemMaxLevel": "1650.00"
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let profile = try await client.armoryProfile(for: "홍길동")

        XCTAssertEqual(profile.characterName, "홍길동")
        XCTAssertEqual(profile.characterLevel, 60)
    }

    func test_armoryEquipment_decodesArray() async throws {
        mockSession.stubbedData = """
        [
          {
            "Type": "무기",
            "Name": "태양의검",
            "Icon": "icon.png",
            "Grade": "고대"
          }
        ]
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let equipment = try await client.armoryEquipment(for: "홍길동")

        XCTAssertEqual(equipment.count, 1)
        XCTAssertEqual(equipment[0].type, "무기")
        XCTAssertEqual(equipment[0].grade, "고대")
    }

    func test_armory_decodesAggregateWithProfile() async throws {
        mockSession.stubbedData = """
        {
          "ArmoryProfile": {
            "CharacterName": "홍길동",
            "CharacterLevel": 60,
            "CharacterClassName": "워로드",
            "ServerName": "루페온",
            "ItemAvgLevel": "1640.00",
            "ItemMaxLevel": "1650.00"
          },
          "ArmoryEquipment": null,
          "ArmoryAvatars": null,
          "ArmorySkills": null
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let armory = try await client.armory(for: "홍길동")

        XCTAssertEqual(armory.armoryProfile?.characterName, "홍길동")
        XCTAssertNil(armory.armoryEquipment)
    }

    private func makeResponse(statusCode: Int = 200) -> URLResponse {
        HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }
}
