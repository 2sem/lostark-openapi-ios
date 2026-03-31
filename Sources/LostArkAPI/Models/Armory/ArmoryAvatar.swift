import Foundation

public struct ArmoryAvatar: Codable {
    public let type: String
    public let name: String
    public let icon: String
    public let grade: String
    public let isSet: Bool
    public let isInner: Bool

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case name = "Name"
        case icon = "Icon"
        case grade = "Grade"
        case isSet = "IsSet"
        case isInner = "IsInner"
    }
}
