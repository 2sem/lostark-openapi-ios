import Foundation

public struct ArmoryCombatSkill: Codable {
    public let name: String
    public let icon: String
    public let level: Int
    public let type: String
    public let tooltip: String?

    enum CodingKeys: String, CodingKey {
        case name = "Name"
        case icon = "Icon"
        case level = "Level"
        case type = "Type"
        case tooltip = "Tooltip"
    }
}
