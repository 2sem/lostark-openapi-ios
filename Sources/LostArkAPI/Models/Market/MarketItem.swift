import Foundation

public struct MarketItemPage: Codable {
    public let pageNo: Int
    public let pageSize: Int
    public let totalCount: Int
    public let items: [MarketItem]?

    enum CodingKeys: String, CodingKey {
        case pageNo = "PageNo"
        case pageSize = "PageSize"
        case totalCount = "TotalCount"
        case items = "Items"
    }
}

public struct MarketItem: Codable, Identifiable {
    public let id: Int
    public let name: String
    public let grade: String
    public let icon: String
    public let bundleCount: Int
    public let tradeRemainCount: Int?
    public let yesterdayAvgPrice: Double
    public let recentPrice: Int
    public let currentMinPrice: Int

    enum CodingKeys: String, CodingKey {
        case id = "Id"
        case name = "Name"
        case grade = "Grade"
        case icon = "Icon"
        case bundleCount = "BundleCount"
        case tradeRemainCount = "TradeRemainCount"
        case yesterdayAvgPrice = "YDayAvgPrice"
        case recentPrice = "RecentPrice"
        case currentMinPrice = "CurrentMinPrice"
    }
}
