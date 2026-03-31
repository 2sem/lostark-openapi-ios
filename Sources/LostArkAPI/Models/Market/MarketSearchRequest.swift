import Foundation

public struct MarketSearchRequest: Encodable {
    public enum SortField: String, Encodable {
        case grade = "GRADE"
        case yesterdayAvgPrice = "YDAY_AVG_PRICE"
        case recentPrice = "RECENT_PRICE"
        case currentMinPrice = "CURRENT_MIN_PRICE"
    }

    public enum SortCondition: String, Encodable {
        case asc = "ASC"
        case desc = "DESC"
    }

    public let sort: SortField
    public let categoryCode: Int?
    public let itemTier: Int?
    public let itemGrade: String?
    public let itemName: String?
    public let characterClass: String?
    public let pageNo: Int
    public let sortCondition: SortCondition

    public init(
        sort: SortField = .currentMinPrice,
        categoryCode: Int? = nil,
        itemTier: Int? = nil,
        itemGrade: String? = nil,
        itemName: String? = nil,
        characterClass: String? = nil,
        pageNo: Int = 1,
        sortCondition: SortCondition = .desc
    ) {
        self.sort = sort
        self.categoryCode = categoryCode
        self.itemTier = itemTier
        self.itemGrade = itemGrade
        self.itemName = itemName
        self.characterClass = characterClass
        self.pageNo = pageNo
        self.sortCondition = sortCondition
    }

    enum CodingKeys: String, CodingKey {
        case sort = "Sort"
        case categoryCode = "CategoryCode"
        case itemTier = "ItemTier"
        case itemGrade = "ItemGrade"
        case itemName = "ItemName"
        case characterClass = "CharacterClass"
        case pageNo = "PageNo"
        case sortCondition = "SortCondition"
    }
}

public struct MarketTradeRequest: Encodable {
    public let sort: MarketSearchRequest.SortField
    public let categoryCode: Int?
    public let itemTier: Int?
    public let itemGrade: String?
    public let itemName: String?
    public let characterClass: String?
    public let pageNo: Int
    public let sortCondition: MarketSearchRequest.SortCondition

    public init(
        sort: MarketSearchRequest.SortField = .recentPrice,
        categoryCode: Int? = nil,
        itemTier: Int? = nil,
        itemGrade: String? = nil,
        itemName: String? = nil,
        characterClass: String? = nil,
        pageNo: Int = 1,
        sortCondition: MarketSearchRequest.SortCondition = .desc
    ) {
        self.sort = sort
        self.categoryCode = categoryCode
        self.itemTier = itemTier
        self.itemGrade = itemGrade
        self.itemName = itemName
        self.characterClass = characterClass
        self.pageNo = pageNo
        self.sortCondition = sortCondition
    }

    enum CodingKeys: String, CodingKey {
        case sort = "Sort"
        case categoryCode = "CategoryCode"
        case itemTier = "ItemTier"
        case itemGrade = "ItemGrade"
        case itemName = "ItemName"
        case characterClass = "CharacterClass"
        case pageNo = "PageNo"
        case sortCondition = "SortCondition"
    }
}
