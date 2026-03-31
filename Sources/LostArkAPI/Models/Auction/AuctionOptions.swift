import Foundation

public struct AuctionOptions: Codable {
    public struct OptionGroup: Codable {
        public let type: String
        public let options: [OptionItem]

        public struct OptionItem: Codable {
            public let tripodIndex: Int?
            public let tripodName: String?
            public let name: String
            public let class_: String?

            enum CodingKeys: String, CodingKey {
                case tripodIndex = "TripodIndex"
                case tripodName = "TripodName"
                case name = "Name"
                case class_ = "Class"
            }
        }

        enum CodingKeys: String, CodingKey {
            case type = "Type"
            case options = "Options"
        }
    }

    public let maxItemLevel: Int?
    public let itemGrades: [String]?
    public let itemTiers: [Int]?
    public let classes: [String]?
    public let skillOptions: [OptionGroup]?
    public let etcOptions: [OptionGroup]?

    enum CodingKeys: String, CodingKey {
        case maxItemLevel = "MaxItemLevel"
        case itemGrades = "ItemGrades"
        case itemTiers = "ItemTiers"
        case classes = "Classes"
        case skillOptions = "SkillOptions"
        case etcOptions = "EtcOptions"
    }
}
