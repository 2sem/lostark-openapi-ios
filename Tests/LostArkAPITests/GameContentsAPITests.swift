import XCTest
@testable import LostArkAPI

final class GameContentsAPITests: XCTestCase {
    func test_calendar_decodesEvents() async throws {
        let json = """
        [{
          "CategoryName": "군단장 레이드",
          "ContentsName": "발탄",
          "ContentsIcon": "icon.png",
          "MinItemLevel": 1415,
          "StartTimes": ["2026-04-01T00:00:00"],
          "Location": "발탄 영역",
          "RewardItems": [{"Name": "가디언의 숨결", "Icon": "item.png", "Grade": "일반"}]
        }]
        """.data(using: .utf8)!

        let mock = MockURLSession()
        mock.stubbedData = json
        mock.stubbedResponse = HTTPURLResponse(
            url: URL(string: "https://developer-lostark.game.onstove.com")!,
            statusCode: 200, httpVersion: nil, headerFields: nil
        )!
        let client = LostArkClient(httpClient: HTTPClient(configuration: LostArkConfiguration(apiKey: "test"), session: mock))

        let events = try await client.calendar()
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].contentsName, "발탄")
        XCTAssertEqual(events[0].minItemLevel, 1415)
        XCTAssertEqual(events[0].rewardItems?.first?.name, "가디언의 숨결")
    }
}
