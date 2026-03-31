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
        let json = """
        [{"NoticeId": 1, "Title": "점검 공지", "Link": "https://example.com", "Date": "2026-03-31", "Type": "점검"}]
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let notices = try await client.notices()
        XCTAssertEqual(notices.count, 1)
        XCTAssertEqual(notices[0].type, "점검")
        XCTAssertEqual(notices[0].title, "점검 공지")
    }

    func test_events_decodes() async throws {
        let json = """
        [{"EventId": 10, "Title": "봄 이벤트", "Thumbnail": "thumb.png", "StartDate": "2026-03-01", "EndDate": "2026-04-30", "Link": "https://example.com"}]
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let events = try await client.events()
        XCTAssertEqual(events[0].title, "봄 이벤트")
        XCTAssertEqual(events[0].id, 10)
    }

    func test_alarms_decodes() async throws {
        let json = """
        [{"AlarmId": 5, "Title": "레이드 시작", "Date": "2026-04-01", "IsPolling": true}]
        """.data(using: .utf8)!
        mock.stubbedData = json
        mock.stubbedResponse = makeResponse()

        let alarms = try await client.alarms()
        XCTAssertEqual(alarms[0].id, 5)
        XCTAssertTrue(alarms[0].isPolling)
    }
}
