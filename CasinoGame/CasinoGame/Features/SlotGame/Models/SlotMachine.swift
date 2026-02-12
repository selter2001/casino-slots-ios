import Foundation

@Observable
class SlotMachine {
    // Properties
    var reels: [Reel]
    var isSpinning: Bool = false
    var currentBet: Int
    var lastWinAmount: Int = 0
    var winningPositions: Set<WinPosition> = []

    let gameInfo: GameInfo
    private let payoutCalculator = PayoutCalculator()

    // Initialize with game configuration
    init(gameInfo: GameInfo) {
        self.gameInfo = gameInfo
        self.currentBet = gameInfo.minBet
        self.reels = (0..<gameInfo.columns).map { _ in Reel(rowCount: gameInfo.rows) }
    }

    // Spin the reels (async with staggered reel stops)
    func spin(balance: CoinBalance) {
        // Guard: can't spin if already spinning or can't afford bet
        guard !isSpinning else { return }
        guard balance.canAfford(currentBet) else { return }

        // Deduct bet
        balance.placeBet(currentBet)

        // Reset state
        isSpinning = true
        lastWinAmount = 0
        winningPositions = []

        // Randomize all reels
        for i in 0..<reels.count {
            reels[i].randomize()
        }

        // Staggered reel stops with async Task
        Task { @MainActor in
            let baseDelay: UInt64 = 1_000_000_000 // 1 second in nanoseconds
            let reelDelay: UInt64 = 300_000_000   // 0.3 seconds

            // Calculate total delay for all reels to stop
            let totalDelay = baseDelay + (UInt64(reels.count - 1) * reelDelay)

            // Sleep for total duration
            try? await Task.sleep(nanoseconds: totalDelay)

            // All reels have stopped
            isSpinning = false

            // Evaluate result
            evaluateResult(balance: balance)
        }
    }

    // Evaluate spin result and apply winnings
    private func evaluateResult(balance: CoinBalance) {
        // Build 2D grid from reels: grid[row][column]
        var grid: [[Symbol]] = []
        for row in 0..<gameInfo.rows {
            var rowSymbols: [Symbol] = []
            for column in 0..<gameInfo.columns {
                rowSymbols.append(reels[column].symbols[row])
            }
            grid.append(rowSymbols)
        }

        // Calculate payout (will use gameInfo.paylinePatterns when implemented in Task 2)
        // For now, using just horizontal patterns as placeholder
        let horizontalPattern = HorizontalPaylines()
        let (totalWin, positions, _) = payoutCalculator.calculatePayout(grid: grid, bet: currentBet, patterns: [horizontalPattern])

        // Apply winnings if any
        if totalWin > 0 {
            lastWinAmount = totalWin
            winningPositions = positions
            balance.addWinnings(totalWin)
        }
    }

    // Adjust bet by a delta amount (clamped to min/max)
    func adjustBet(by amount: Int) {
        let newBet = currentBet + amount
        setBet(newBet)
    }

    // Set bet directly (clamped to min/max, stepped to nearest 10)
    func setBet(_ amount: Int) {
        // Round to nearest 10
        let rounded = (amount / 10) * 10
        // Clamp to game limits
        currentBet = max(gameInfo.minBet, min(gameInfo.maxBet, rounded))
    }
}
