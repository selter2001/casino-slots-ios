import SwiftUI

struct Symbol: Identifiable, Equatable, Hashable {
    let id = UUID()
    let name: String
    let sfSymbolName: String
    let multiplier: Int
    let color: Color

    static let allSymbols: [Symbol] = [
        Symbol(name: "Cherry", sfSymbolName: "heart.fill", multiplier: 2, color: .red),
        Symbol(name: "Lemon", sfSymbolName: "star.fill", multiplier: 3, color: .yellow),
        Symbol(name: "Bar", sfSymbolName: "square.fill", multiplier: 5, color: .blue),
        Symbol(name: "Seven", sfSymbolName: "7.circle.fill", multiplier: 10, color: .purple),
        Symbol(name: "Diamond", sfSymbolName: "diamond.fill", multiplier: 15, color: .cyan),
        Symbol(name: "Crown", sfSymbolName: "crown.fill", multiplier: 25, color: .orange)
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
