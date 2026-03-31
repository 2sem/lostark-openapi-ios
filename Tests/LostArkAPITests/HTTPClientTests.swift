import XCTest
@testable import LostArkAPI

final class HTTPClientTests: XCTestCase {
    private var client: HTTPClient!
    private var mockSession: MockURLSession!
    private let config = LostArkConfiguration(apiKey: "test-key")

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()
        client = HTTPClient(configuration: config, session: mockSession)
    }

    func test_rateLimitInfo_fromHeaders_parsesAllValues() {
        let headers: [AnyHashable: Any] = [
            "X-RateLimit-Limit": "100",
            "X-RateLimit-Remaining": "99",
            "X-RateLimit-Reset": "1700000000"
        ]

        let info = RateLimitInfo.from(headers: headers)

        XCTAssertNotNil(info)
        XCTAssertEqual(info?.limit, 100)
        XCTAssertEqual(info?.remaining, 99)
        XCTAssertEqual(info?.resetAt, Date(timeIntervalSince1970: 1_700_000_000))
    }

    func test_endpoint_urlRequest_buildsGetWithQueryAndAuthHeaders() throws {
        let endpoint = Endpoint(
            path: "/characters",
            queryItems: [URLQueryItem(name: "q", value: "berserker")]
        )

        let request = try endpoint.urlRequest(configuration: config)

        XCTAssertEqual(request.httpMethod, "GET")
        XCTAssertEqual(request.url?.absoluteString, "https://developer-lostark.game.onstove.com/characters?q=berserker")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "bearer test-key")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
    }

    func test_endpoint_urlRequest_encodesBodyForPost() throws {
        struct Payload: Encodable {
            let pageNo: Int
        }

        let endpoint = Endpoint(path: "/markets/items", method: .POST, body: Payload(pageNo: 1))

        let request = try endpoint.urlRequest(configuration: config)

        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertNotNil(request.httpBody)
        XCTAssertEqual(String(data: request.httpBody ?? Data(), encoding: .utf8), #"{"pageNo":1}"#)
    }

    func test_execute_decodesSuccessResponse_andStoresRateLimitInfo() async throws {
        struct Sample: Codable, Equatable {
            let id: Int
        }

        let expected = Sample(id: 42)
        mockSession.stubbedData = try JSONEncoder().encode(expected)
        mockSession.stubbedResponse = HTTPURLResponse(
            url: config.baseURL,
            statusCode: 200,
            httpVersion: nil,
            headerFields: [
                "X-RateLimit-Limit": "100",
                "X-RateLimit-Remaining": "98",
                "X-RateLimit-Reset": "1700000000"
            ]
        )!

        let result: Sample = try await client.execute(Endpoint(path: "/test"))

        XCTAssertEqual(result, expected)
        XCTAssertEqual(client.lastRateLimitInfo?.limit, 100)
        XCTAssertEqual(client.lastRateLimitInfo?.remaining, 98)
    }

    func test_execute_throwsUnauthorized_on401() async {
        mockSession.stubbedData = Data()
        mockSession.stubbedResponse = HTTPURLResponse(url: config.baseURL, statusCode: 401, httpVersion: nil, headerFields: nil)!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected unauthorized error")
        } catch LostArkError.unauthorized {
            // expected
        } catch {
            XCTFail("Wrong error: \(error)")
        }
    }

    func test_execute_throwsNotFound_on404() async {
        mockSession.stubbedData = Data()
        mockSession.stubbedResponse = HTTPURLResponse(url: config.baseURL, statusCode: 404, httpVersion: nil, headerFields: nil)!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected notFound error")
        } catch LostArkError.notFound {
            // expected
        } catch {
            XCTFail("Wrong error: \(error)")
        }
    }

    func test_lastRateLimitInfo_keepsLastSuccessfulSnapshot_whenRequestFails() async throws {
        mockSession.stubbedData = Data("{}".utf8)
        mockSession.stubbedResponse = HTTPURLResponse(
            url: config.baseURL,
            statusCode: 200,
            httpVersion: nil,
            headerFields: [
                "X-RateLimit-Limit": "100",
                "X-RateLimit-Remaining": "90",
                "X-RateLimit-Reset": "1700000000"
            ]
        )!

        let _: EmptyResponse = try await client.execute(Endpoint(path: "/test-success"))

        mockSession.stubbedData = Data()
        mockSession.stubbedResponse = HTTPURLResponse(
            url: config.baseURL,
            statusCode: 404,
            httpVersion: nil,
            headerFields: [
                "X-RateLimit-Limit": "100",
                "X-RateLimit-Remaining": "12",
                "X-RateLimit-Reset": "1800000000"
            ]
        )!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test-not-found"))
            XCTFail("Expected notFound error")
        } catch LostArkError.notFound {
            XCTAssertEqual(client.lastRateLimitInfo?.limit, 100)
            XCTAssertEqual(client.lastRateLimitInfo?.remaining, 90)
            XCTAssertEqual(client.lastRateLimitInfo?.resetAt, Date(timeIntervalSince1970: 1_700_000_000))
        } catch {
            XCTFail("Wrong error: \(error)")
        }
    }

    func test_execute_throwsRateLimitExceeded_on429() async {
        mockSession.stubbedData = Data()
        mockSession.stubbedResponse = HTTPURLResponse(
            url: config.baseURL,
            statusCode: 429,
            httpVersion: nil,
            headerFields: [
                "X-RateLimit-Limit": "100",
                "X-RateLimit-Remaining": "0",
                "X-RateLimit-Reset": "1700000000"
            ]
        )!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected rateLimitExceeded error")
        } catch LostArkError.rateLimitExceeded(let resetAt) {
            XCTAssertEqual(resetAt.timeIntervalSince1970, 1_700_000_000, accuracy: 1)
        } catch {
            XCTFail("Wrong error: \(error)")
        }
    }

    func test_execute_throws_httpError_on_500() async {
        mockSession.stubbedData = "Internal Server Error".data(using: .utf8)!
        mockSession.stubbedResponse = HTTPURLResponse(url: config.baseURL, statusCode: 500, httpVersion: nil, headerFields: nil)!

        do {
            let _: EmptyResponse = try await client.execute(Endpoint(path: "/test"))
            XCTFail("Expected throw")
        } catch LostArkError.httpError(let code, _) {
            XCTAssertEqual(code, 500)
        } catch { XCTFail("Wrong error: \(error)") }
    }
}

private struct EmptyResponse: Codable {}
