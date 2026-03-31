import Foundation
import XCTest
@testable import LostArkAPI

final class AuctionAPITests: XCTestCase {
    private var client: LostArkClient!
    private var mockSession: MockURLSession!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()

        let configuration = LostArkConfiguration(apiKey: "test-key")
        let httpClient = HTTPClient(configuration: configuration, session: mockSession)
        client = LostArkClient(httpClient: httpClient)
    }

    func test_searchAuctions_decodesPage() async throws {
        mockSession.stubbedData = """
        {
          "PageNo": 1,
          "PageSize": 10,
          "TotalCount": 1,
          "Items": [
            {
              "Name": "유물 목걸이",
              "Grade": "유물",
              "Tier": 3,
              "Icon": "icon.png",
              "AuctionInfo": {
                "StartPrice": 1000,
                "BuyPrice": 5000,
                "BidPrice": 1000,
                "EndDate": "2026-04-01T00:00:00",
                "BidCount": 0,
                "BidStartPrice": 1000,
                "IsRingSelling": false
              }
            }
          ]
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let page = try await client.searchAuctions(AuctionSearchRequest(itemGrade: "유물"))

        XCTAssertEqual(page.items?.first?.name, "유물 목걸이")
        XCTAssertEqual(page.items?.first?.auctionInfo.buyPrice, 5000)
    }

    func test_auctionOptions_decodes() async throws {
        mockSession.stubbedData = """
        {"MaxItemLevel": 1700, "ItemGrades": ["유물","고대"], "ItemTiers": [3,4], "Classes": [], "SkillOptions": [], "EtcOptions": []}
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let options = try await client.auctionOptions()
        XCTAssertEqual(options.maxItemLevel, 1700)
        XCTAssertEqual(options.itemGrades, ["유물", "고대"])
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
