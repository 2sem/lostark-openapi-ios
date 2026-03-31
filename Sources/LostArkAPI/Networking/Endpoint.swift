import Foundation

enum HTTPMethod: String {
    case GET
    case POST
}

struct Endpoint {
    let path: String
    let method: HTTPMethod
    let queryItems: [URLQueryItem]?
    private let body: AnyEncodable?

    init(path: String, method: HTTPMethod = .GET, queryItems: [URLQueryItem]? = nil) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = nil
    }

    init<T: Encodable>(path: String, method: HTTPMethod = .GET, queryItems: [URLQueryItem]? = nil, body: T) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = AnyEncodable(body)
    }

    func urlRequest(configuration: LostArkConfiguration) throws -> URLRequest {
        let normalizedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        let endpointURL = configuration.baseURL.appendingPathComponent(normalizedPath)

        guard var components = URLComponents(url: endpointURL, resolvingAgainstBaseURL: false) else {
            throw LostArkError.invalidConfiguration("Could not construct URL for path: \(path)")
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw LostArkError.invalidConfiguration("Could not construct URL for path: \(path)")
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        return request
    }
}

private struct AnyEncodable: Encodable {
    private let encodeImplementation: (Encoder) throws -> Void

    init<T: Encodable>(_ value: T) {
        self.encodeImplementation = value.encode(to:)
    }

    func encode(to encoder: Encoder) throws {
        try encodeImplementation(encoder)
    }
}
