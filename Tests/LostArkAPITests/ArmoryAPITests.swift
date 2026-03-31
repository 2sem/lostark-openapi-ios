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

    func test_armoryAvatars_decodesArray_andUsesAvatarsPath() async throws {
        mockSession.stubbedData = """
        [
          {
            "Type": "상의",
            "Name": "전설 아바타",
            "Icon": "avatar.png",
            "Grade": "전설",
            "IsSet": true,
            "IsInner": false
          }
        ]
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let avatars = try await client.armoryAvatars(for: "홍길동")

        XCTAssertEqual(avatars.first?.name, "전설 아바타")
        XCTAssertEqual(avatars.first?.isSet, true)
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/avatars")
    }

    func test_armoryCombatSkills_encodesSlashInCharacterName() async throws {
        mockSession.stubbedData = """
        [
          {
            "Name": "버스트 캐넌",
            "Icon": "skill.png",
            "Level": 12,
            "Type": "일반",
            "Tooltip": "tooltip"
          }
        ]
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        _ = try await client.armoryCombatSkills(for: "A/B")

        assertLastRequest(path: "/armories/characters/A%2FB/combat-skills")
    }

    func test_armoryEngravings_decodesSlotsAndEffects() async throws {
        mockSession.stubbedData = """
        {
          "Engravings": [
            { "Slot": 1, "Name": "원한", "Icon": "eng.png", "Tooltip": null }
          ],
          "Effects": [
            { "Name": "원한 Lv.3", "Description": "보스 피해 증가" }
          ]
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let engravings = try await client.armoryEngravings(for: "홍길동")

        XCTAssertEqual(engravings.engravings?.first?.name, "원한")
        XCTAssertEqual(engravings.effects?.first?.description, "보스 피해 증가")
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/engravings")
    }

    func test_armoryCards_decodesCards() async throws {
        mockSession.stubbedData = """
        {
          "Cards": [
            {
              "Slot": 1,
              "Name": "세리아",
              "Icon": "card.png",
              "AwakeCount": 2,
              "AwakeTotal": 5,
              "Grade": "전설",
              "Tooltip": null
            }
          ],
          "Effects": []
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let cards = try await client.armoryCards(for: "홍길동")

        XCTAssertEqual(cards.cards?.first?.awakeCount, 2)
        XCTAssertEqual(cards.cards?.first?.name, "세리아")
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/cards")
    }

    func test_armoryGems_decodesGemsAndEffects() async throws {
        mockSession.stubbedData = """
        {
          "Gems": [
            {
              "Slot": 1,
              "Name": "홍염의 보석",
              "Icon": "gem.png",
              "Level": 10,
              "Grade": "유물",
              "Tooltip": null
            }
          ],
          "Effects": [
            {
              "GemSlot": 1,
              "Name": "버스트 캐넌",
              "Description": "피해 증가",
              "Icon": "effect.png",
              "Tooltip": null
            }
          ]
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let gems = try await client.armoryGems(for: "홍길동")

        XCTAssertEqual(gems.gems?.first?.level, 10)
        XCTAssertEqual(gems.effects?.first?.name, "버스트 캐넌")
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/gems")
    }

    func test_armoryColosseum_decodesSeasonAndRank() async throws {
        mockSession.stubbedData = """
        {
          "SeasonInfo": {
            "SeasonName": "시즌3",
            "VictoryPoint": 10,
            "DefeatPoint": 2,
            "DrawPoint": 1
          },
          "Rank": {
            "RankName": "골드",
            "RankIcon": "rank.png",
            "RankLastMmr": 1800
          },
          "PreRank": null
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let colosseum = try await client.armoryColosseum(for: "홍길동")

        XCTAssertEqual(colosseum.seasonInfo?.seasonName, "시즌3")
        XCTAssertEqual(colosseum.rank?.rankLastMmr, 1800)
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/colosseums")
    }

    func test_armoryCollectibles_decodesArray() async throws {
        mockSession.stubbedData = """
        [
          {
            "Type": "모코코 씨앗",
            "Icon": "seed.png",
            "Point": 1200,
            "MaxPoint": 1300,
            "CollectiblePoints": [
              { "PointName": "토토이크", "MaxPoint": 50, "Point": 50 }
            ]
          }
        ]
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let collectibles = try await client.armoryCollectibles(for: "홍길동")

        XCTAssertEqual(collectibles.first?.type, "모코코 씨앗")
        XCTAssertEqual(collectibles.first?.collectiblePoints.first?.pointName, "토토이크")
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/collectibles")
    }

    func test_arkPassive_decodesElectedAndPoints() async throws {
        mockSession.stubbedData = """
        {
          "IsElected": true,
          "Points": [{ "Name": "진화", "Value": 80 }],
          "Evolutions": [
            {
              "Name": "진화 노드",
              "Icon": "evo.png",
              "Description": "설명",
              "Grade": "유물",
              "Level": 1
            }
          ],
          "Engravings": []
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let passive = try await client.arkPassive(for: "홍길동")

        XCTAssertTrue(passive.isElected)
        XCTAssertEqual(passive.points?.first?.name, "진화")
        assertLastRequest(path: "/armories/characters/%ED%99%8D%EA%B8%B8%EB%8F%99/arkpassive")
    }

    private func assertLastRequest(path: String, method: String = "GET") {
        guard let request = mockSession.lastRequest else {
            return XCTFail("Expected request to be captured")
        }

        XCTAssertEqual(request.httpMethod, method)
        XCTAssertEqual(request.url?.path, path)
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
