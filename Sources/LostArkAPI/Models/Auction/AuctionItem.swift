import Foundation

public struct AuctionItemPage: Codable {
    public let pageNo: Int
    public let pageSize: Int
    public let totalCount: Int
    public let items: [AuctionItem]?

    enum CodingKeys: String, CodingKey {
        case pageNo = "PageNo"
        case pageSize = "PageSize"
        case totalCount = "TotalCount"
        case items = "Items"
    }
}

public struct AuctionItem: Codable, Identifiable {
    public let name: String
    public let grade: String
    public let tier: Int
    public let level: Int?
    public let icon: String
    public let auctionInfo: AuctionInfo
    public let options: [ItemOption]?

    public var id: String { name + String(auctionInfo.startPrice) }

    public struct AuctionInfo: Codable {
        public let startPrice: Int
        public let buyPrice: Int?
        public let bidPrice: Int
        public let endDate: String
        public let bidCount: Int
        public let bidStartPrice: Int
        public let isRingSelling: Bool

        enum CodingKeys: String, CodingKey {
            case startPrice = "StartPrice"
            case buyPrice = "BuyPrice"
            case bidPrice = "BidPrice"
            case endDate = "EndDate"
            case bidCount = "BidCount"
            case bidStartPrice = "BidStartPrice"
            case isRingSelling = "IsRingSelling"
        }
    }

    public struct ItemOption: Codable {
        public let type: String
        public let optionName: String
        public let optionNameTripod: String?
        public let value: Double
        public let isPenalty: Bool
        public let className: String?

        enum CodingKeys: String, CodingKey {
            case type = "Type"
            case optionName = "OptionName"
            case optionNameTripod = "OptionNameTripod"
            case value = "Value"
            case isPenalty = "IsPenalty"
            case className = "ClassName"
        }
    }

    enum CodingKeys: String, CodingKey {
        case name = "Name"
        case grade = "Grade"
        case tier = "Tier"
        case level = "Level"
        case icon = "Icon"
        case auctionInfo = "AuctionInfo"
        case options = "Options"
    }
}
