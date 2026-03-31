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
}
