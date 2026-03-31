import Foundation

public struct AuctionSearchRequest: Encodable {
    public enum SortField: String, Encodable {
        case bidStartPrice = "BIDSTART_PRICE"
        case buyPrice = "BUY_PRICE"
        case expireDate = "EXPIREDATE"
        case itemGrade = "ITEM_GRADE"
        case itemLevel = "ITEM_LEVEL"
        case itemQuality = "ITEM_QUALITY"
    }

    public struct SkillOption: Encodable {
        public let firstOption: Int
        public let secondOption: Int
        public let minValue: Int
        public let maxValue: Int

        public init(firstOption: Int, secondOption: Int, minValue: Int = 0, maxValue: Int = 0) {
            self.firstOption = firstOption
            self.secondOption = secondOption
            self.minValue = minValue
            self.maxValue = maxValue
        }

        enum CodingKeys: String, CodingKey {
            case firstOption = "FirstOption"
            case secondOption = "SecondOption"
            case minValue = "MinValue"
            case maxValue = "MaxValue"
        }
    }

    public let itemLevelMin: Int
    public let itemLevelMax: Int
    public let itemGradeQuality: Int?
    public let skillOptions: [SkillOption]?
    public let etcOptions: [SkillOption]?
    public let sort: SortField
    public let categoryCode: Int?
    public let characterClass: String?
    public let itemTier: Int?
    public let itemGrade: String?
    public let itemName: String?
    public let pageNo: Int
    public let sortCondition: MarketSearchRequest.SortCondition

    public init(
        itemLevelMin: Int = 0,
        itemLevelMax: Int = 0,
        itemGradeQuality: Int? = nil,
        skillOptions: [SkillOption]? = nil,
        etcOptions: [SkillOption]? = nil,
        sort: SortField = .buyPrice,
        categoryCode: Int? = nil,
        characterClass: String? = nil,
        itemTier: Int? = nil,
        itemGrade: String? = nil,
        itemName: String? = nil,
        pageNo: Int = 1,
        sortCondition: MarketSearchRequest.SortCondition = .asc
    ) {
        self.itemLevelMin = itemLevelMin
        self.itemLevelMax = itemLevelMax
        self.itemGradeQuality = itemGradeQuality
        self.skillOptions = skillOptions
        self.etcOptions = etcOptions
        self.sort = sort
        self.categoryCode = categoryCode
        self.characterClass = characterClass
        self.itemTier = itemTier
        self.itemGrade = itemGrade
        self.itemName = itemName
        self.pageNo = pageNo
        self.sortCondition = sortCondition
    }

    enum CodingKeys: String, CodingKey {
        case itemLevelMin = "ItemLevelMin"
        case itemLevelMax = "ItemLevelMax"
        case itemGradeQuality = "ItemGradeQuality"
        case skillOptions = "SkillOptions"
        case etcOptions = "EtcOptions"
        case sort = "Sort"
        case categoryCode = "CategoryCode"
        case characterClass = "CharacterClass"
        case itemTier = "ItemTier"
        case itemGrade = "ItemGrade"
        case itemName = "ItemName"
        case pageNo = "PageNo"
        case sortCondition = "SortCondition"
    }
}
