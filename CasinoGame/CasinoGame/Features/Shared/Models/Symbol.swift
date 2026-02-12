import SwiftUI

struct Symbol: Identifiable, Equatable, Hashable {
    enum SymbolType {
        case standard
        case wild
        case scatter
    }

    let id = UUID()
    let name: String
    let sfSymbolName: String
    let multiplier: Int
    let color: Color
    let type: SymbolType

    // Check if this symbol matches another (accounting for Wild substitution)
    // Wild symbols match any standard symbol, but Scatter does not participate in Wild matching
    func matches(_ other: Symbol) -> Bool {
        // Wild matches any standard symbol (not scatter)
        if self.type == .wild && other.type == .standard { return true }
        if other.type == .wild && self.type == .standard { return true }
        // Both Wild matches
        if self.type == .wild && other.type == .wild { return true }
        // Scatter never matches via Wild
        if self.type == .scatter || other.type == .scatter { return false }
        // Standard symbols match by name
        return self.name == other.name
    }

    static let allSymbols: [Symbol] = [
        Symbol(name: "Cherry", sfSymbolName: "heart.fill", multiplier: 2, color: .red, type: .standard),
        Symbol(name: "Lemon", sfSymbolName: "star.fill", multiplier: 3, color: .yellow, type: .standard),
        Symbol(name: "Bar", sfSymbolName: "square.fill", multiplier: 5, color: .blue, type: .standard),
        Symbol(name: "Seven", sfSymbolName: "7.circle.fill", multiplier: 10, color: .purple, type: .standard),
        Symbol(name: "Diamond", sfSymbolName: "diamond.fill", multiplier: 15, color: .cyan, type: .standard),
        Symbol(name: "Crown", sfSymbolName: "crown.fill", multiplier: 25, color: .orange, type: .standard)
    ]

    static func random(count: Int) -> [Symbol] {
        var weightedPool: [Symbol] = []
        for symbol in allSymbols {
            let weight = 26 - symbol.multiplier
            for _ in 0..<weight {
                weightedPool.append(symbol)
            }
        }
        var result: [Symbol] = []
        for _ in 0..<count {
            let randomIndex = Int.random(in: 0..<weightedPool.count)
            result.append(weightedPool[randomIndex])
        }
        return result
    }

    static func == (lhs: Symbol, rhs: Symbol) -> Bool {
        lhs.name == rhs.name
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
}

// MARK: - Game Symbol Sets

extension Symbol {
    struct GameSymbolSet {
        let symbols: [Symbol]

        func random(count: Int) -> [Symbol] {
            var weightedPool: [Symbol] = []
            for symbol in symbols {
                let weight: Int
                switch symbol.type {
                case .wild:
                    weight = 3
                case .scatter:
                    weight = 5
                case .standard:
                    weight = 26 - symbol.multiplier
                }
                for _ in 0..<weight {
                    weightedPool.append(symbol)
                }
            }
            var result: [Symbol] = []
            for _ in 0..<count {
                let randomIndex = Int.random(in: 0..<weightedPool.count)
                result.append(weightedPool[randomIndex])
            }
            return result
        }
    }

    // Classic Fortune (5x3) - Red/yellow/blue/purple/cyan/orange theme
    static let classicFortune = GameSymbolSet(symbols: [
        Symbol(name: "Heart", sfSymbolName: "heart.fill", multiplier: 2, color: .red, type: .standard),
        Symbol(name: "Star", sfSymbolName: "star.fill", multiplier: 3, color: .yellow, type: .standard),
        Symbol(name: "Square", sfSymbolName: "square.fill", multiplier: 5, color: .blue, type: .standard),
        Symbol(name: "Seven", sfSymbolName: "7.circle.fill", multiplier: 8, color: .purple, type: .standard),
        Symbol(name: "Diamond", sfSymbolName: "diamond.fill", multiplier: 12, color: .cyan, type: .standard),
        Symbol(name: "Crown", sfSymbolName: "crown.fill", multiplier: 20, color: .orange, type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .yellow, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Lucky Sevens (5x3) - Purple/orange/red/yellow/green/gold theme
    static let luckySevens = GameSymbolSet(symbols: [
        Symbol(name: "Seven", sfSymbolName: "7.circle.fill", multiplier: 2, color: .purple, type: .standard),
        Symbol(name: "Bolt", sfSymbolName: "bolt.fill", multiplier: 3, color: .orange, type: .standard),
        Symbol(name: "Flame", sfSymbolName: "flame.fill", multiplier: 5, color: .red, type: .standard),
        Symbol(name: "Bell", sfSymbolName: "bell.fill", multiplier: 8, color: .yellow, type: .standard),
        Symbol(name: "Clover", sfSymbolName: "suit.club.fill", multiplier: 12, color: .green, type: .standard),
        Symbol(name: "Trophy", sfSymbolName: "trophy.fill", multiplier: 20, color: Color(red: 1.0, green: 0.84, blue: 0.0), type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .yellow, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Diamond Rush (5x3) - Cyan/teal/blue/mint/indigo/white theme
    static let diamondRush = GameSymbolSet(symbols: [
        Symbol(name: "Diamond", sfSymbolName: "diamond.fill", multiplier: 2, color: .cyan, type: .standard),
        Symbol(name: "Half Diamond", sfSymbolName: "diamond.bottomhalf.filled", multiplier: 3, color: .teal, type: .standard),
        Symbol(name: "Hexagon", sfSymbolName: "hexagon.fill", multiplier: 5, color: .blue, type: .standard),
        Symbol(name: "Triangle", sfSymbolName: "triangle.fill", multiplier: 8, color: .mint, type: .standard),
        Symbol(name: "Seal", sfSymbolName: "seal.fill", multiplier: 12, color: .indigo, type: .standard),
        Symbol(name: "Shield", sfSymbolName: "shield.fill", multiplier: 20, color: .white, type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .cyan, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Retro Slots (3x3) - Red/gold/yellow/green/pink/orange theme
    static let retroSlots = GameSymbolSet(symbols: [
        Symbol(name: "Heart", sfSymbolName: "heart.fill", multiplier: 2, color: .red, type: .standard),
        Symbol(name: "Star", sfSymbolName: "star.fill", multiplier: 3, color: Color(red: 1.0, green: 0.84, blue: 0.0), type: .standard),
        Symbol(name: "Bell", sfSymbolName: "bell.fill", multiplier: 5, color: .yellow, type: .standard),
        Symbol(name: "Clover", sfSymbolName: "suit.club.fill", multiplier: 8, color: .green, type: .standard),
        Symbol(name: "Leaf", sfSymbolName: "leaf.fill", multiplier: 12, color: .pink, type: .standard),
        Symbol(name: "Sun", sfSymbolName: "sun.max.fill", multiplier: 20, color: .orange, type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .yellow, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Fruit Frenzy (3x3) - Green/orange/blue/red/white/yellow theme
    static let fruitFrenzy = GameSymbolSet(symbols: [
        Symbol(name: "Leaf", sfSymbolName: "leaf.fill", multiplier: 2, color: .green, type: .standard),
        Symbol(name: "Sun", sfSymbolName: "sun.max.fill", multiplier: 3, color: .orange, type: .standard),
        Symbol(name: "Drop", sfSymbolName: "drop.fill", multiplier: 5, color: .blue, type: .standard),
        Symbol(name: "Flame", sfSymbolName: "flame.fill", multiplier: 8, color: .red, type: .standard),
        Symbol(name: "Snowflake", sfSymbolName: "snowflake", multiplier: 12, color: .white, type: .standard),
        Symbol(name: "Bolt", sfSymbolName: "bolt.fill", multiplier: 20, color: .yellow, type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .yellow, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Mystic Grid (4x4) - Purple/indigo/violet/teal/blue/pink theme
    static let mysticGrid = GameSymbolSet(symbols: [
        Symbol(name: "Moon", sfSymbolName: "moon.fill", multiplier: 2, color: .purple, type: .standard),
        Symbol(name: "Moon Stars", sfSymbolName: "moon.stars.fill", multiplier: 3, color: .indigo, type: .standard),
        Symbol(name: "Wand", sfSymbolName: "wand.and.stars", multiplier: 5, color: Color(red: 0.58, green: 0.4, blue: 0.7), type: .standard),
        Symbol(name: "Eye", sfSymbolName: "eye.fill", multiplier: 8, color: .teal, type: .standard),
        Symbol(name: "Hand", sfSymbolName: "hand.raised.fill", multiplier: 12, color: .blue, type: .standard),
        Symbol(name: "Tornado", sfSymbolName: "tornado", multiplier: 20, color: .pink, type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .indigo, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Cosmic Reels (4x4) - Blue/cyan/white/yellow/silver/orange theme
    static let cosmicReels = GameSymbolSet(symbols: [
        Symbol(name: "Globe", sfSymbolName: "globe.americas.fill", multiplier: 2, color: .blue, type: .standard),
        Symbol(name: "Star of Life", sfSymbolName: "staroflife.fill", multiplier: 3, color: .cyan, type: .standard),
        Symbol(name: "Hexgrid", sfSymbolName: "circle.hexagongrid.fill", multiplier: 5, color: .white, type: .standard),
        Symbol(name: "Sun", sfSymbolName: "sun.max.fill", multiplier: 8, color: .yellow, type: .standard),
        Symbol(name: "Moon", sfSymbolName: "moon.fill", multiplier: 12, color: Color(red: 0.75, green: 0.75, blue: 0.75), type: .standard),
        Symbol(name: "Sparkle", sfSymbolName: "sparkle", multiplier: 20, color: .orange, type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .cyan, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])

    // Wild Safari (4x4) - Brown/orange/green/red/blue/amber theme
    static let wildSafari = GameSymbolSet(symbols: [
        Symbol(name: "Paw", sfSymbolName: "pawprint.fill", multiplier: 2, color: .brown, type: .standard),
        Symbol(name: "Hare", sfSymbolName: "hare.fill", multiplier: 3, color: .orange, type: .standard),
        Symbol(name: "Tortoise", sfSymbolName: "tortoise.fill", multiplier: 5, color: .green, type: .standard),
        Symbol(name: "Bird", sfSymbolName: "bird.fill", multiplier: 8, color: .red, type: .standard),
        Symbol(name: "Fish", sfSymbolName: "fish.fill", multiplier: 12, color: .blue, type: .standard),
        Symbol(name: "Ant", sfSymbolName: "ant.fill", multiplier: 20, color: Color(red: 1.0, green: 0.75, blue: 0.0), type: .standard),
        Symbol(name: "Wild", sfSymbolName: "star.circle.fill", multiplier: 5, color: .yellow, type: .wild),
        Symbol(name: "Scatter", sfSymbolName: "sparkles", multiplier: 0, color: .white, type: .scatter)
    ])
}
