import Foundation

public struct NewsEvent: Codable, Identifiable {
    public let id: Int
    public let title: String
    public let thumbnail: String
    public let startDate: String
    public let endDate: String
    public let rewardDate: String?
    public let url: String

    enum CodingKeys: String, CodingKey {
        case id = "EventId"
        case title = "Title"
        case thumbnail = "Thumbnail"
        case startDate = "StartDate"
        case endDate = "EndDate"
        case rewardDate = "RewardDate"
        case url = "Link"
    }
}
