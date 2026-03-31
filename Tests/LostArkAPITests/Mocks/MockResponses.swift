import Foundation

enum MockResponses {
    static let siblings = """
    [
      {
        "ServerName": "루페온",
        "CharacterName": "테스트캐릭",
        "CharacterLevel": 60,
        "CharacterClassName": "워로드",
        "ItemAvgLevel": "1620.00",
        "ItemMaxLevel": "1630.00"
      }
    ]
    """.data(using: .utf8)!
}
