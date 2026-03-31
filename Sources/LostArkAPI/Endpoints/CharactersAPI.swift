import Foundation

public extension LostArkClient {
    func siblings(of characterName: String) async throws -> [CharacterSummary] {
        let encodedCharacterName = characterName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? characterName
        let endpoint = Endpoint(path: "/characters/\(encodedCharacterName)/siblings")
        return try await httpClient.execute(endpoint)
    }
}
