import Foundation

public struct RateLimitInfo: Equatable {
    public let limit: Int
    public let remaining: Int
    public let resetAt: Date

    public init(limit: Int, remaining: Int, resetAt: Date) {
        self.limit = limit
        self.remaining = remaining
        self.resetAt = resetAt
    }

    static func from(headers: [AnyHashable: Any]) -> RateLimitInfo? {
        guard
            let limit = headerValue(named: "X-RateLimit-Limit", in: headers).flatMap(Int.init),
            let remaining = headerValue(named: "X-RateLimit-Remaining", in: headers).flatMap(Int.init),
            let resetEpoch = headerValue(named: "X-RateLimit-Reset", in: headers).flatMap(Double.init)
        else {
            return nil
        }

        return RateLimitInfo(
            limit: limit,
            remaining: remaining,
            resetAt: Date(timeIntervalSince1970: resetEpoch)
        )
    }

    private static func headerValue(named headerName: String, in headers: [AnyHashable: Any]) -> String? {
        for (key, value) in headers {
            guard
                let keyString = key as? String,
                keyString.caseInsensitiveCompare(headerName) == .orderedSame
            else {
                continue
            }

            if let stringValue = value as? String {
                return stringValue
            }

            return String(describing: value)
        }

        return nil
    }
}
