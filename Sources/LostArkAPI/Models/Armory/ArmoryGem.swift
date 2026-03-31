import Foundation

public struct ArmoryGem: Codable {
    public struct Gem: Codable {
        public let slot: Int
        public let name: String
        public let icon: String
        public let level: Int
        public let grade: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case slot = "Slot"
            case name = "Name"
            case icon = "Icon"
            case level = "Level"
            case grade = "Grade"
            case tooltip = "Tooltip"
        }
    }

    public struct GemEffect: Codable {
        public let gemSlot: Int
        public let name: String
        public let description: String
        public let icon: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case gemSlot = "GemSlot"
            case name = "Name"
            case description = "Description"
            case icon = "Icon"
            case tooltip = "Tooltip"
        }
    }

    public let gems: [Gem]?
    public let effects: [GemEffect]?

    enum CodingKeys: String, CodingKey {
        case gems = "Gems"
        case effects = "Effects"
    }
}
