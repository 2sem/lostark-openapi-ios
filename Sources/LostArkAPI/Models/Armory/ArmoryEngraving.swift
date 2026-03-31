import Foundation

public struct ArmoryEngraving: Codable {
    public struct Slot: Codable {
        public let slot: Int
        public let name: String
        public let icon: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case slot = "Slot"
            case name = "Name"
            case icon = "Icon"
            case tooltip = "Tooltip"
        }
    }

    public struct Effect: Codable {
        public let name: String
        public let description: String

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case description = "Description"
        }
    }

    public let engravings: [Slot]?
    public let effects: [Effect]?

    enum CodingKeys: String, CodingKey {
        case engravings = "Engravings"
        case effects = "Effects"
    }
}
