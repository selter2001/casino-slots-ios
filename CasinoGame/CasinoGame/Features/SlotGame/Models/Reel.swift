import Foundation

struct Reel: Identifiable {
    let id = UUID()
    var symbols: [Symbol]

    // Initialize reel with random symbols for the given row count
    init(rowCount: Int) {
        self.symbols = Symbol.random(count: rowCount)
    }

    // Replace all symbols with new random ones
    mutating func randomize() {
        symbols = Symbol.random(count: symbols.count)
    }
}
