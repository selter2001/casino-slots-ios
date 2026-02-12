import Foundation

struct PayoutCalculator {
    // Calculate payout and winning positions for a grid of symbols
    // Returns: (totalWin, winningPositions, scatterCount)
    func calculatePayout(grid: [[Symbol]], bet: Int, patterns: [PaylinePattern]) -> (totalWin: Int, winPositions: Set<WinPosition>, scatterCount: Int) {
        var totalWin = 0
        var winPositions = Set<WinPosition>()

        let rows = grid.count
        let columns = grid.first?.count ?? 0

        // Evaluate all payline patterns
        for pattern in patterns {
            let paylines = pattern.paylines(rows: rows, columns: columns)

            for payline in paylines {
                // Extract symbols along this payline
                var lineSymbols: [Symbol] = []
                for position in payline {
                    // Bounds check
                    guard position.row < rows,
                          position.column < grid[position.row].count else {
                        continue
                    }
                    lineSymbols.append(grid[position.row][position.column])
                }

                // Evaluate this payline with Wild substitution
                if let (payout, positions) = evaluatePayline(lineSymbols, payline: payline, bet: bet) {
                    totalWin += payout
                    winPositions.formUnion(positions)
                }
            }
        }

        // Count scatter symbols across entire grid
        var scatterCount = 0
        for row in grid {
            for symbol in row {
                if symbol.type == .scatter {
                    scatterCount += 1
                }
            }
        }

        return (totalWin, winPositions, scatterCount)
    }

    // Evaluate a single payline with Wild substitution
    private func evaluatePayline(_ lineSymbols: [Symbol], payline: [WinPosition], bet: Int) -> (payout: Int, positions: Set<WinPosition>)? {
        guard !lineSymbols.isEmpty else { return nil }

        // Find the first non-Wild, non-Scatter symbol to use as line symbol
        var lineSymbol: Symbol?
        for symbol in lineSymbols {
            if symbol.type == .standard {
                lineSymbol = symbol
                break
            }
        }

        // If no standard symbol found, check if we have all Wilds
        if lineSymbol == nil {
            // Check if first symbol is Wild
            if lineSymbols[0].type == .wild {
                lineSymbol = lineSymbols[0]
            } else {
                // Line starts with Scatter or something else — no win
                return nil
            }
        }

        guard let baseSymbol = lineSymbol else { return nil }

        // Count consecutive matches from left
        var matchCount = 0
        for symbol in lineSymbols {
            // Scatter breaks the chain
            if symbol.type == .scatter {
                break
            }

            // Check if this symbol matches the line symbol (accounting for Wild)
            if baseSymbol.matches(symbol) {
                matchCount += 1
            } else {
                break
            }
        }

        // Minimum 3 consecutive symbols for a win
        guard matchCount >= 3 else { return nil }

        // Calculate payout using the base symbol's multiplier
        // 3-match = 1x multiplier, 4-match = 2x, 5-match = 3x
        let payout = bet * baseSymbol.multiplier * (matchCount - 2)

        // Collect winning positions
        var positions = Set<WinPosition>()
        for i in 0..<matchCount {
            positions.insert(payline[i])
        }

        return (payout, positions)
    }
}
