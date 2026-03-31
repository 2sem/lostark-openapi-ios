import Foundation

public struct ArmoryColosseum: Codable {
    public struct Rank: Codable {
        public let rankName: String
        public let rankIcon: String
        public let rankLastMmr: Int

        enum CodingKeys: String, CodingKey {
            case rankName = "RankName"
            case rankIcon = "RankIcon"
            case rankLastMmr = "RankLastMmr"
        }
    }

    public struct SeasonInfo: Codable {
        public let seasonName: String
        public let victoryPoint: Int
        public let defeatPoint: Int
        public let drawPoint: Int

        enum CodingKeys: String, CodingKey {
            case seasonName = "SeasonName"
            case victoryPoint = "VictoryPoint"
            case defeatPoint = "DefeatPoint"
            case drawPoint = "DrawPoint"
        }
    }

    public let seasonInfo: SeasonInfo?
    public let rank: Rank?
    public let preRank: Rank?

    enum CodingKeys: String, CodingKey {
        case seasonInfo = "SeasonInfo"
        case rank = "Rank"
        case preRank = "PreRank"
    }
}
