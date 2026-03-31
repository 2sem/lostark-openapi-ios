import Foundation

public struct CharacterSummary: Codable, Identifiable, Equatable {
    public var id: String { serverName + characterName }

    public let serverName: String
    public let characterName: String
    public let characterLevel: Int
    public let characterClassName: String
    public let itemAvgLevel: String
    public let itemMaxLevel: String

    public init(
        serverName: String,
        characterName: String,
        characterLevel: Int,
        characterClassName: String,
        itemAvgLevel: String,
        itemMaxLevel: String
    ) {
        self.serverName = serverName
        self.characterName = characterName
        self.characterLevel = characterLevel
        self.characterClassName = characterClassName
        self.itemAvgLevel = itemAvgLevel
        self.itemMaxLevel = itemMaxLevel
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.serverName = try container.decode(String.self, forKey: .serverName)
        self.characterName = try container.decode(String.self, forKey: .characterName)
        self.characterLevel = try container.decode(Int.self, forKey: .characterLevel)
        self.characterClassName = try container.decode(String.self, forKey: .characterClassName)
        self.itemAvgLevel = try container.decode(String.self, forKey: .itemAvgLevel)
        self.itemMaxLevel = try container.decodeIfPresent(String.self, forKey: .itemMaxLevel) ?? ""
    }

    enum CodingKeys: String, CodingKey {
        case serverName = "ServerName"
        case characterName = "CharacterName"
        case characterLevel = "CharacterLevel"
        case characterClassName = "CharacterClassName"
        case itemAvgLevel = "ItemAvgLevel"
        case itemMaxLevel = "ItemMaxLevel"
    }
}
