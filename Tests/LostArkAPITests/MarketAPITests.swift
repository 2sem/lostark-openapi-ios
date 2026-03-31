import Foundation
import XCTest
@testable import LostArkAPI

final class MarketAPITests: XCTestCase {
    private var client: LostArkClient!
    private var mockSession: MockURLSession!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()

        let configuration = LostArkConfiguration(apiKey: "test-key")
        let httpClient = HTTPClient(configuration: configuration, session: mockSession)
        client = LostArkClient(httpClient: httpClient)
    }

    func test_searchMarket_decodesItemPage() async throws {
        mockSession.stubbedData = """
        {
          "PageNo": 1,
          "PageSize": 10,
          "TotalCount": 1,
          "Items": [
            {
              "Id": 66102504,
              "Name": "명예의 파편 주머니(소)",
              "Grade": "일반",
              "Icon": "icon.png",
              "BundleCount": 500,
              "YDayAvgPrice": 0.5,
              "RecentPrice": 1,
              "CurrentMinPrice": 1
            }
          ]
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let page = try await client.searchMarket(MarketSearchRequest(itemName: "명예의 파편"))

        XCTAssertEqual(page.totalCount, 1)
        XCTAssertEqual(page.items?.first?.name, "명예의 파편 주머니(소)")
    }

    func test_marketOptions_decodes() async throws {
        mockSession.stubbedData = """
        {
          "Categories": [],
          "ItemGrades": ["일반", "고급"],
          "ItemTiers": [3, 4],
          "Classes": []
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let options = try await client.marketOptions()

        XCTAssertEqual(options.itemGrades, ["일반", "고급"])
        XCTAssertEqual(options.itemTiers, [3, 4])
    }

    func test_marketItemHistory_decodesArray() async throws {
        mockSession.stubbedData = """
        [{"Id":66102504,"Name":"명예의 파편 주머니(소)","Grade":"일반","Icon":"icon.png","BundleCount":500,"YDayAvgPrice":0.5,"RecentPrice":1,"CurrentMinPrice":1}]
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let items = try await client.marketItemHistory(itemId: 66102504)

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].id, 66102504)
    }

    func test_recentTrades_postsRequest_andDecodesPage() async throws {
        mockSession.stubbedData = """
        {
          "PageNo": 2,
          "PageSize": 10,
          "TotalCount": 1,
          "Items": [
            {
              "Id": 66102504,
              "Name": "명예의 파편 주머니(소)",
              "Grade": "일반",
              "Icon": "icon.png",
              "BundleCount": 500,
              "TradeRemainCount": 15,
              "YDayAvgPrice": 0.5,
              "RecentPrice": 1,
              "CurrentMinPrice": 2
            }
          ]
        }
        """.data(using: .utf8)!
        mockSession.stubbedResponse = makeResponse()

        let request = MarketTradeRequest(
            sort: .recentPrice,
            categoryCode: 50000,
            itemTier: 3,
            itemGrade: "일반",
            itemName: "명예의 파편",
            characterClass: "워로드",
            pageNo: 2,
            sortCondition: .asc
        )

        let page = try await client.recentTrades(request)

        XCTAssertEqual(page.pageNo, 2)
        XCTAssertEqual(page.items?.first?.tradeRemainCount, 15)

        guard let lastRequest = mockSession.lastRequest else {
            return XCTFail("Expected request to be captured")
        }

        XCTAssertEqual(lastRequest.httpMethod, "POST")
        XCTAssertEqual(lastRequest.url?.path, "/markets/trades")

        let body = try XCTUnwrap(lastRequest.httpBody)
        let payload = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual(payload["Sort"] as? String, "RECENT_PRICE")
        XCTAssertEqual(payload["SortCondition"] as? String, "ASC")
        XCTAssertEqual(payload["PageNo"] as? Int, 2)
        XCTAssertEqual(payload["ItemName"] as? String, "명예의 파편")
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
