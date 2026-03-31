import Foundation

public extension LostArkClient {
    func armory(for characterName: String) async throws -> ArmoryCharacter {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)"))
    }

    func armoryProfile(for characterName: String) async throws -> ArmoryProfile {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/profiles"))
    }

    func armoryEquipment(for characterName: String) async throws -> [ArmoryEquipment] {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/equipment"))
    }

    func armoryAvatars(for characterName: String) async throws -> [ArmoryAvatar] {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/avatars"))
    }

    func armoryCombatSkills(for characterName: String) async throws -> [ArmoryCombatSkill] {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/combat-skills"))
    }

    func armoryEngravings(for characterName: String) async throws -> ArmoryEngraving {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/engravings"))
    }

    func armoryCards(for characterName: String) async throws -> ArmoryCard {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/cards"))
    }

    func armoryGems(for characterName: String) async throws -> ArmoryGem {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/gems"))
    }

    func armoryColosseum(for characterName: String) async throws -> ArmoryColosseum {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/colosseums"))
    }

    func armoryCollectibles(for characterName: String) async throws -> [ArmoryCollectible] {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/collectibles"))
    }

    func arkPassive(for characterName: String) async throws -> ArkPassive {
        let encoded = characterName.encodedPathSegment
        return try await httpClient.execute(Endpoint(path: "/armories/characters/\(encoded)/arkpassive"))
    }
}

private extension String {
    var encodedPathSegment: String {
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove(charactersIn: "/")
        return addingPercentEncoding(withAllowedCharacters: allowed) ?? self
    }
}
