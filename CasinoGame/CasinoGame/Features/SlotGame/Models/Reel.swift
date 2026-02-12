import Foundation

struct Reel: Identifiable {
    let id = UUID()
    var symbols: [Symbol]

    // Initialize reel with random symbols for the given row count
    init(rowCount: Int, symbolSet: Symbol.GameSymbolSet) {
        self.symbols = symbolSet.random(count: rowCount)
    }

    // Replace all symbols with new random ones
    mutating func randomize(symbolSet: Symbol.GameSymbolSet) {
        symbols = symbolSet.random(count: symbols.count)
    }
}
