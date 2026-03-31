import Foundation

public struct CalendarEvent: Codable, Identifiable {
    public var id: String { categoryName + contentsName }
    public let categoryName: String
    public let contentsName: String
    public let contentsIcon: String
    public let minItemLevel: Int
    public let startTimes: [String]?
    public let location: String?
    public let rewardItems: [RewardItem]?

    public struct RewardItem: Codable {
        public let name: String
        public let icon: String
        public let grade: String
        public let startTimes: [String]?

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case icon = "Icon"
            case grade = "Grade"
            case startTimes = "StartTimes"
        }
    }

    enum CodingKeys: String, CodingKey {
        case categoryName = "CategoryName"
        case contentsName = "ContentsName"
        case contentsIcon = "ContentsIcon"
        case minItemLevel = "MinItemLevel"
        case startTimes = "StartTimes"
        case location = "Location"
        case rewardItems = "RewardItems"
    }
}
