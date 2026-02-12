import Foundation

// Position of a symbol in the grid (column, row)
struct WinPosition: Hashable {
    let column: Int
    let row: Int
}

// Protocol for defining payline patterns
protocol PaylinePattern {
    func paylines(rows: Int, columns: Int) -> [[WinPosition]]
}

// Horizontal paylines: one per row, left to right
struct HorizontalPaylines: PaylinePattern {
    func paylines(rows: Int, columns: Int) -> [[WinPosition]] {
        var result: [[WinPosition]] = []
        for row in 0..<rows {
            var line: [WinPosition] = []
            for column in 0..<columns {
                line.append(WinPosition(column: column, row: row))
            }
            result.append(line)
        }
        return result
    }
}

// Diagonal paylines: only for square grids (rows == columns)
struct DiagonalPaylines: PaylinePattern {
    func paylines(rows: Int, columns: Int) -> [[WinPosition]] {
        // Only generate diagonals for square grids
        guard rows == columns else { return [] }

        var result: [[WinPosition]] = []

        // Top-left to bottom-right diagonal
        var diagonal1: [WinPosition] = []
        for i in 0..<rows {
            diagonal1.append(WinPosition(column: i, row: i))
        }
        result.append(diagonal1)

        // Top-right to bottom-left diagonal
        var diagonal2: [WinPosition] = []
        for i in 0..<rows {
            diagonal2.append(WinPosition(column: i, row: rows - 1 - i))
        }
        result.append(diagonal2)

        return result
    }
}

// V-shaped paylines: only for 5x3 grids
struct VPaylines: PaylinePattern {
    func paylines(rows: Int, columns: Int) -> [[WinPosition]] {
        // Only generate V-patterns for 5x3 grids
        guard rows == 3 && columns == 5 else { return [] }

        var result: [[WinPosition]] = []

        // V shape: row indices 0,1,2,1,0 (top-middle-bottom-middle-top)
        let vPattern: [WinPosition] = [
            WinPosition(column: 0, row: 0),
            WinPosition(column: 1, row: 1),
            WinPosition(column: 2, row: 2),
            WinPosition(column: 3, row: 1),
            WinPosition(column: 4, row: 0)
        ]
        result.append(vPattern)

        // Inverted V: row indices 2,1,0,1,2 (bottom-middle-top-middle-bottom)
        let invertedVPattern: [WinPosition] = [
            WinPosition(column: 0, row: 2),
            WinPosition(column: 1, row: 1),
            WinPosition(column: 2, row: 0),
            WinPosition(column: 3, row: 1),
            WinPosition(column: 4, row: 2)
        ]
        result.append(invertedVPattern)

        return result
    }
}
