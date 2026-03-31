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

    func test_notFound_equalsSelf() {
        XCTAssertEqual(LostArkError.notFound, LostArkError.notFound)
    }

    func test_unauthorized_equalsSelf() {
        XCTAssertEqual(LostArkError.unauthorized, LostArkError.unauthorized)
    }

    func test_invalidConfiguration_withSameMessage_areEqual() {
        XCTAssertEqual(
            LostArkError.invalidConfiguration("missing base URL"),
            LostArkError.invalidConfiguration("missing base URL")
        )
    }

    func test_invalidConfiguration_withDifferentMessage_areNotEqual() {
        XCTAssertNotEqual(
            LostArkError.invalidConfiguration("missing base URL"),
            LostArkError.invalidConfiguration("empty API key")
        )
    }

    func test_decodingError_withSameDetail_areEqual() {
        XCTAssertEqual(
            LostArkError.decodingError("missing field name"),
            LostArkError.decodingError("missing field name")
        )
    }

    func test_networkError_withSameReason_areEqual() {
        XCTAssertEqual(
            LostArkError.networkError("timed out"),
            LostArkError.networkError("timed out")
        )
    }
}
