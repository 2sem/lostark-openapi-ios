import Foundation

public final class LostArkClient {
    let httpClient: HTTPClient

    public init(configuration: LostArkConfiguration) {
        self.httpClient = HTTPClient(configuration: configuration)
    }

    init(httpClient: HTTPClient) {
        self.httpClient = httpClient;
    }

    /// Rate-limit headers from the most recent successful (2xx) response.
    ///
    /// This value is a shared client-level snapshot. If multiple requests are in flight,
    /// whichever successful request finishes last wins.
    public var lastRateLimitInfo: RateLimitInfo? {
        httpClient.lastRateLimitInfo;
    }
}
