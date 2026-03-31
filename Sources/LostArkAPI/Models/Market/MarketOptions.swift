import Foundation

public struct MarketOptions: Codable {
    public struct Category: Codable {
        public let subs: [Sub]?

        public struct Sub: Codable {
            public let code: Int
            public let codeName: String

            enum CodingKeys: String, CodingKey {
                case code = "Code"
                case codeName = "CodeName"
            }
        }

        enum CodingKeys: String, CodingKey {
            case subs = "Subs"
        }
    }

    public let categories: [Category]?
    public let itemGrades: [String]?
    public let itemTiers: [Int]?
    public let classes: [String]?

    enum CodingKeys: String, CodingKey {
        case categories = "Categories"
        case itemGrades = "ItemGrades"
        case itemTiers = "ItemTiers"
        case classes = "Classes"
    }
}
