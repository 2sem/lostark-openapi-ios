import Foundation

public struct ArmoryProfile: Codable {
    public let characterName: String
    public let characterLevel: Int
    public let characterClassName: String
    public let serverName: String
    public let itemAvgLevel: String
    public let itemMaxLevel: String
    public let attackPower: Int?
    public let maxHp: Int?
    public let title: String?
    public let guildName: String?
    public let usingCustomStr: String?

    enum CodingKeys: String, CodingKey {
        case characterName = "CharacterName"
        case characterLevel = "CharacterLevel"
        case characterClassName = "CharacterClassName"
        case serverName = "ServerName"
        case itemAvgLevel = "ItemAvgLevel"
        case itemMaxLevel = "ItemMaxLevel"
        case attackPower = "AttackPower"
        case maxHp = "MaxHp"
        case title = "Title"
        case guildName = "GuildName"
        case usingCustomStr = "UsingCustomStr"
    }
}
