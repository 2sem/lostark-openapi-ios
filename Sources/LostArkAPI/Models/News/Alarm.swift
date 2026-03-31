import Foundation

public struct Alarm: Codable, Identifiable {
    public let id: Int
    public let title: String
    public let date: String
    public let isPolling: Bool

    enum CodingKeys: String, CodingKey {
        case id = "AlarmId"
        case title = "Title"
        case date = "Date"
        case isPolling = "IsPolling"
    }
}
