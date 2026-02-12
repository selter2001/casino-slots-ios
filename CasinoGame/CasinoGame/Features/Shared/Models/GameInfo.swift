import Foundation

struct GameInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let iconName: String
    let rows: Int
    let columns: Int
    let minBet: Int
    let maxBet: Int

    // Static collection of all available games
    static let allGames: [GameInfo] = [
        GameInfo(
            id: "classic-fortune",
            name: "Classic Fortune",
            description: "The timeless classic — match symbols across 5 reels for big wins!",
            iconName: "crown.fill",
            rows: 3,
            columns: 5,
            minBet: 10,
            maxBet: 1000
        )
    ]
}
