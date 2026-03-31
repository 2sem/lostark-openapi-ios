import Foundation

public extension LostArkClient {
    func calendar() async throws -> [CalendarEvent] {
        return try await httpClient.execute(Endpoint(path: "/gamecontents/calendar"))
    }
}
