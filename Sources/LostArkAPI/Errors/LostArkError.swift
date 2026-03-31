import Foundation

public enum LostArkError: Error, Equatable {
    case invalidConfiguration(String)
    case httpError(statusCode: Int, message: String?)
    case rateLimitExceeded(resetAt: Date)
    case decodingError(String)
    case networkError(String)
    case notFound
    case unauthorized

    public static func == (lhs: LostArkError, rhs: LostArkError) -> Bool {
        switch (lhs, rhs) {
        case (.notFound, .notFound), (.unauthorized, .unauthorized): return true
        case (.rateLimitExceeded(let a), .rateLimitExceeded(let b)): return a == b
        case (.httpError(let a, let c), .httpError(let b, let d)): return a == b && c == d
        case (.invalidConfiguration(let a), .invalidConfiguration(let b)): return a == b
        case (.decodingError(let a), .decodingError(let b)): return a == b
        case (.networkError(let a), .networkError(let b)): return a == b
        default: return false
        }
    }
}
