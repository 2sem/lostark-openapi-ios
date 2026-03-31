import Foundation

public extension LostArkClient {
    func marketOptions() async throws -> MarketOptions {
        try await httpClient.execute(Endpoint(path: "/markets/options"))
    }

    func marketItemHistory(itemId: Int) async throws -> [MarketItem] {
        try await httpClient.execute(Endpoint(path: "/markets/items/\(itemId)"))
    }

    func searchMarket(_ request: MarketSearchRequest) async throws -> MarketItemPage {
        try await httpClient.execute(Endpoint(path: "/markets/items", method: .POST, body: request))
    }

    func recentTrades(_ request: MarketTradeRequest) async throws -> MarketItemPage {
        try await httpClient.execute(Endpoint(path: "/markets/trades", method: .POST, body: request))
    }
}
