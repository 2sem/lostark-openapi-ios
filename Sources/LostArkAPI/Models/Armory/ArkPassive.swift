import Foundation

public struct ArkPassive: Codable {
    public struct PassivePoint: Codable {
        public let name: String
        public let value: Int

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case value = "Value"
        }
    }

    public struct Evolution: Codable {
        public let name: String
        public let icon: String
        public let description: String
        public let grade: String
        public let level: Int

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case icon = "Icon"
            case description = "Description"
            case grade = "Grade"
            case level = "Level"
        }
    }

    public let isElected: Bool
    public let points: [PassivePoint]?
    public let evolutions: [Evolution]?
    public let engravings: [Evolution]?

    enum CodingKeys: String, CodingKey {
        case isElected = "IsElected"
        case points = "Points"
        case evolutions = "Evolutions"
        case engravings = "Engravings"
    }
}
