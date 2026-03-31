import Foundation

public final class LostArkClient {
    let httpClient: HTTPClient

    public init(configuration: LostArkConfiguration) {
        self.httpClient = HTTPClient(configuration: configuration)
    }

    init(httpClient: HTTPClient) {
        self.httpClient = httpClient;
    }

    public var lastRateLimitInfo: RateLimitInfo? {
        httpClient.lastRateLimitInfo;
    }
}
