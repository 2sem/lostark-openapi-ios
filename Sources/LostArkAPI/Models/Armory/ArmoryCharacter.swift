import Foundation

public struct ArmoryCharacter: Codable {
    public let armoryProfile: ArmoryProfile?
    public let armoryEquipment: [ArmoryEquipment]?
    public let armoryAvatars: [ArmoryAvatar]?
    public let armorySkills: [ArmoryCombatSkill]?
    public let armoryEngraving: ArmoryEngraving?
    public let armoryCard: ArmoryCard?
    public let armoryGem: ArmoryGem?
    public let colosseumInfo: ArmoryColosseum?
    public let collectibles: [ArmoryCollectible]?
    public let arkPassive: ArkPassive?

    enum CodingKeys: String, CodingKey {
        case armoryProfile = "ArmoryProfile"
        case armoryEquipment = "ArmoryEquipment"
        case armoryAvatars = "ArmoryAvatars"
        case armorySkills = "ArmorySkills"
        case armoryEngraving = "ArmoryEngraving"
        case armoryCard = "ArmoryCard"
        case armoryGem = "ArmoryGem"
        case colosseumInfo = "ColosseumInfo"
        case collectibles = "Collectibles"
        case arkPassive = "ArkPassive"
    }
}
