import SwiftUI

struct Symbol: Identifiable, Equatable, Hashable {
    let id = UUID()
    let name: String
    let sfSymbolName: String
    let multiplier: Int
    let color: Color

    // Static pool of all available symbols
    static let allSymbols: [Symbol] = [
        Symbol(name: "Cherry", sfSymbolName: "circle.fill", multiplier: 2, color: .red),
        Symbol(name: "Lemon", sfSymbolName: "star.fill", multiplier: 3, color: .yellow),
        Symbol(name: "Bar", sfSymbolName: "square.fill", multiplier: 5, color: .blue),
        Symbol(name: "Seven", sfSymbolName: "diamond.fill", multiplier: 10, color: .purple),
        Symbol(name: "Diamond", sfSymbolName: "suit.diamond.fill", multiplier: 15, color: .cyan),
        Symbol(name: "Crown", sfSymbolName: "crown.fill", multiplier: 25, color: .orange)
    ]

    // Returns random symbols with weighted distribution (lower multipliers appear more often)
    static func random(count: Int) -> [Symbol] {
        // Build weighted pool: weight = 26 - multiplier
        // Cherry (2): weight 24
        // Lemon (3): weight 23
        // Bar (5): weight 21
        // Seven (10): weight 16
        // Diamond (15): weight 11
        // Crown (25): weight 1
        var weightedPool: [Symbol] = []

        for symbol in allSymbols {
            let weight = 26 - symbol.multiplier
            for _ in 0..<weight {
                weightedPool.append(symbol)
            }
        }

        // Pick random symbols from weighted pool
        var result: [Symbol] = []
        for _ in 0..<count {
            let randomIndex = Int.random(in: 0..<weightedPool.count)
            result.append(weightedPool[randomIndex])
        }

        return result
    }

    // Custom Equatable: compare by name only (two "Cherry" symbols are equal even with different UUIDs)
    static func == (lhs: Symbol, rhs: Symbol) -> Bool {
        lhs.name == rhs.name
    }

    // Custom Hashable: hash by name only
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
}
