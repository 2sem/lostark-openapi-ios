import Foundation

public struct ItemElement: Codable {
    public let type: String?
    public let value: String?

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case value = "Value"
    }
}
