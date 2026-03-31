import Foundation

public struct Notice: Codable, Identifiable {
    public let id: Int
    public let title: String
    public let url: String
    public let date: String
    public let type: String

    enum CodingKeys: String, CodingKey {
        case id = "NoticeId"
        case title = "Title"
        case url = "Link"
        case date = "Date"
        case type = "Type"
    }
}
