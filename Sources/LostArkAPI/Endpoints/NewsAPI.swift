import Foundation

public extension LostArkClient {
    func notices(searchText: String? = nil, type: String? = nil) async throws -> [Notice] {
        var queryItems: [URLQueryItem] = [];
        if let searchText { queryItems.append(URLQueryItem(name: "searchText", value: searchText)); }
        if let type { queryItems.append(URLQueryItem(name: "type", value: type)); }
        return try await httpClient.execute(
            Endpoint(path: "/news/notices", queryItems: queryItems.isEmpty ? nil : queryItems)
        );
    }

    func events() async throws -> [NewsEvent] {
        return try await httpClient.execute(Endpoint(path: "/news/events"));
    }

    func alarms() async throws -> [Alarm] {
        return try await httpClient.execute(Endpoint(path: "/news/alarms"));
    }
}
