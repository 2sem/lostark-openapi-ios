import Foundation

public extension LostArkClient {
    func auctionOptions() async throws -> AuctionOptions {
        try await httpClient.execute(Endpoint(path: "/auctions/options"))
    }

    func searchAuctions(_ request: AuctionSearchRequest) async throws -> AuctionItemPage {
        try await httpClient.execute(Endpoint(path: "/auctions/items", method: .POST, body: request))
    }
}
