import Foundation

public struct ArmoryCard: Codable {
    public struct CardEffect: Codable {
        public let index: Int
        public let cardSlots: [Int]
        public let items: [CardEffectItem]

        enum CodingKeys: String, CodingKey {
            case index = "Index"
            case cardSlots = "CardSlots"
            case items = "Items"
        }
    }

    public struct CardEffectItem: Codable {
        public let name: String
        public let description: String

        enum CodingKeys: String, CodingKey {
            case name = "Name"
            case description = "Description"
        }
    }

    public struct Card: Codable {
        public let slot: Int
        public let name: String
        public let icon: String
        public let awakeCount: Int
        public let awakeTotal: Int
        public let grade: String
        public let tooltip: String?

        enum CodingKeys: String, CodingKey {
            case slot = "Slot"
            case name = "Name"
            case icon = "Icon"
            case awakeCount = "AwakeCount"
            case awakeTotal = "AwakeTotal"
            case grade = "Grade"
            case tooltip = "Tooltip"
        }
    }

    public let cards: [Card]?
    public let effects: [CardEffect]?

    enum CodingKeys: String, CodingKey {
        case cards = "Cards"
        case effects = "Effects"
    }
}
