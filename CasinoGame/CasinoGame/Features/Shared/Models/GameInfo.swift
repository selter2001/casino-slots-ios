import Foundation
import SwiftUI

struct GameInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let iconName: String
    let rows: Int
    let columns: Int
    let minBet: Int
    let maxBet: Int
    let symbolSet: Symbol.GameSymbolSet
    let accentColor: Color

    // Computed payline patterns based on grid size
    var paylinePatterns: [PaylinePattern] {
        if rows == 3 && columns == 5 {
            // 5x3 games: horizontal + V-patterns
            return [HorizontalPaylines(), VPaylines()]
        } else if rows == 3 && columns == 3 {
            // 3x3 games: horizontal + diagonals
            return [HorizontalPaylines(), DiagonalPaylines()]
        } else if rows == 4 && columns == 4 {
            // 4x4 games: horizontal + diagonals
            return [HorizontalPaylines(), DiagonalPaylines()]
        } else {
            // Fallback: just horizontal
            return [HorizontalPaylines()]
        }
    }

    // Total number of paylines
    var paylineCount: Int {
        paylinePatterns.reduce(0) { total, pattern in
            total + pattern.paylines(rows: rows, columns: columns).count
        }
    }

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
            maxBet: 1000,
            symbolSet: Symbol.classicFortune,
            accentColor: Color(red: 1.0, green: 0.84, blue: 0.0) // Gold
        ),
        GameInfo(
            id: "lucky-sevens",
            name: "Lucky Sevens",
            description: "Stack those sevens for fortune and glory!",
            iconName: "7.circle.fill",
            rows: 3,
            columns: 5,
            minBet: 20,
            maxBet: 2000,
            symbolSet: Symbol.luckySevens,
            accentColor: .purple
        ),
        GameInfo(
            id: "diamond-rush",
            name: "Diamond Rush",
            description: "Precious gems await those who dare to spin!",
            iconName: "diamond.fill",
            rows: 3,
            columns: 5,
            minBet: 10,
            maxBet: 1000,
            symbolSet: Symbol.diamondRush,
            accentColor: .cyan
        ),
        GameInfo(
            id: "retro-slots",
            name: "Retro Slots",
            description: "Old-school charm with modern thrills!",
            iconName: "square.3.layers.3d",
            rows: 3,
            columns: 3,
            minBet: 5,
            maxBet: 500,
            symbolSet: Symbol.retroSlots,
            accentColor: .red
        ),
        GameInfo(
            id: "fruit-frenzy",
            name: "Fruit Frenzy",
            description: "Fresh spins with juicy rewards!",
            iconName: "leaf.fill",
            rows: 3,
            columns: 3,
            minBet: 5,
            maxBet: 500,
            symbolSet: Symbol.fruitFrenzy,
            accentColor: .green
        ),
        GameInfo(
            id: "mystic-grid",
            name: "Mystic Grid",
            description: "Unlock the secrets of the enchanted grid!",
            iconName: "moon.stars.fill",
            rows: 4,
            columns: 4,
            minBet: 15,
            maxBet: 1500,
            symbolSet: Symbol.mysticGrid,
            accentColor: .purple
        ),
        GameInfo(
            id: "cosmic-reels",
            name: "Cosmic Reels",
            description: "Spin among the stars for astronomical wins!",
            iconName: "globe.americas.fill",
            rows: 4,
            columns: 4,
            minBet: 15,
            maxBet: 1500,
            symbolSet: Symbol.cosmicReels,
            accentColor: .blue
        ),
        GameInfo(
            id: "wild-safari",
            name: "Wild Safari",
            description: "Venture into the wild for untamed riches!",
            iconName: "pawprint.fill",
            rows: 4,
            columns: 4,
            minBet: 15,
            maxBet: 1500,
            symbolSet: Symbol.wildSafari,
            accentColor: .orange
        )
    ]

    // Hashable conformance - need to exclude non-hashable types
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: GameInfo, rhs: GameInfo) -> Bool {
        lhs.id == rhs.id
    }
}
