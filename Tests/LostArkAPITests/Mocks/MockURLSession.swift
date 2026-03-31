import Foundation
@testable import LostArkAPI

final class MockURLSession: URLSessionProtocol {
    var stubbedData: Data = Data()
    var stubbedResponse: URLResponse = HTTPURLResponse()
    var stubbedError: Error?
    private(set) var lastRequest: URLRequest?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        lastRequest = request

        if let stubbedError {
            throw stubbedError
        }

        return (stubbedData, stubbedResponse)
    }
}
