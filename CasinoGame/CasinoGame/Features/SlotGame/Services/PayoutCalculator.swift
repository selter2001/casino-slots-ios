import Foundation

struct PayoutCalculator {
    // Calculate payout and winning positions for a grid of symbols
    // Returns: (totalWin, winningPositions)
    func calculatePayout(grid: [[Symbol]], bet: Int) -> (totalWin: Int, winPositions: Set<SlotMachine.WinPosition>) {
        var totalWin = 0
        var winPositions = Set<SlotMachine.WinPosition>()

        // Check each row as a horizontal payline
        for (rowIndex, row) in grid.enumerated() {
            // Scan left-to-right for consecutive matching symbols
            if row.isEmpty { continue }

            let firstSymbol = row[0]
            var matchCount = 1

            // Count consecutive matches from left
            for columnIndex in 1..<row.count {
                if row[columnIndex] == firstSymbol {
                    matchCount += 1
                } else {
                    break // Stop at first non-match
                }
            }

            // Minimum 3 consecutive symbols for a win
            if matchCount >= 3 {
                // Payout formula: bet * multiplier * (matchCount - 2)
                // 3-match = 1x multiplier, 4-match = 2x, 5-match = 3x
                let linePayout = bet * firstSymbol.multiplier * (matchCount - 2)
                totalWin += linePayout

                // Record winning positions
                for columnIndex in 0..<matchCount {
                    winPositions.insert(SlotMachine.WinPosition(column: columnIndex, row: rowIndex))
                }
            }
        }

        return (totalWin, winPositions)
    }
}
