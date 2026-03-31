import Foundation

protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

final class HTTPClient {
    private let session: URLSessionProtocol
    private let configuration: LostArkConfiguration
    private(set) var lastRateLimitInfo: RateLimitInfo?

    init(configuration: LostArkConfiguration, session: URLSessionProtocol = URLSession.shared) {
        self.configuration = configuration
        self.session = session
    }

    func execute<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let request = try endpoint.urlRequest(configuration: configuration)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LostArkError.networkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LostArkError.networkError("Invalid response type")
        }

        let responseRateLimitInfo = RateLimitInfo.from(headers: httpResponse.allHeaderFields)

        switch httpResponse.statusCode {
        case 200 ... 299:
            lastRateLimitInfo = responseRateLimitInfo
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw LostArkError.decodingError(error.localizedDescription)
            }
        case 401:
            throw LostArkError.unauthorized
        case 404:
            throw LostArkError.notFound
        case 429:
            let resetAt = responseRateLimitInfo?.resetAt ?? Date().addingTimeInterval(60)
            throw LostArkError.rateLimitExceeded(resetAt: resetAt)
        default:
            let message = String(data: data, encoding: .utf8)
            throw LostArkError.httpError(statusCode: httpResponse.statusCode, message: message)
        }
    }
}
