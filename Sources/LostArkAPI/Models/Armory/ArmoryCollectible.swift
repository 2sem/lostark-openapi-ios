import Foundation

public struct ArmoryCollectible: Codable {
    public struct CollectiblePoint: Codable {
        public let pointName: String
        public let maxPoint: Int
        public let point: Int

        enum CodingKeys: String, CodingKey {
            case pointName = "PointName"
            case maxPoint = "MaxPoint"
            case point = "Point"
        }
    }

    public let type: String
    public let icon: String
    public let point: Int
    public let maxPoint: Int
    public let collectiblePoints: [CollectiblePoint]

    enum CodingKeys: String, CodingKey {
        case type = "Type"
        case icon = "Icon"
        case point = "Point"
        case maxPoint = "MaxPoint"
        case collectiblePoints = "CollectiblePoints"
    }
}
