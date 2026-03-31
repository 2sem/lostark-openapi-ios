import Foundation

public struct ArmoryEquipment: Codable {
    public let type: String
    public let name: String
    public let icon: String
    public let grade: String
    public let tooltip: String?

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case name = "Name"
        case icon = "Icon"
        case grade = "Grade"
        case tooltip = "Tooltip"
    }
}
