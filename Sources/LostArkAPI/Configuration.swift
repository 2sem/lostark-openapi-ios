import Foundation

public struct LostArkConfiguration {
    public let apiKey: String
    public let baseURL: URL

    public init(apiKey: String, baseURL: URL = URL(string: "https://developer-lostark.game.onstove.com")!) {
        self.apiKey = apiKey;
        self.baseURL = baseURL;
    }
}
