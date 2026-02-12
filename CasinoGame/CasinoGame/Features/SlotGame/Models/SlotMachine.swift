import Foundation
import SwiftUI

@Observable
class SlotMachine {
    // Properties
    var reels: [Reel]
    var isSpinning: Bool = false
    var currentBet: Int
    var lastWinAmount: Int = 0
    var winningPositions: Set<WinPosition> = []
    var lastWinTier: WinTier? = nil
    var scatterCount: Int = 0

    // Quick Spin mode - persisted across app restarts
    var quickSpinEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "quickSpinEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "quickSpinEnabled") }
    }

    // Computed timing properties that respect Quick Spin
    var spinDuration: TimeInterval {
        quickSpinEnabled ? 0.6 : 1.0
    }

    var reelStaggerDelay: TimeInterval {
        quickSpinEnabled ? 0.15 : 0.3
    }

    let gameInfo: GameInfo
    private let payoutCalculator = PayoutCalculator()

    // Initialize with game configuration
    init(gameInfo: GameInfo) {
        self.gameInfo = gameInfo
        self.currentBet = gameInfo.minBet
        self.reels = (0..<gameInfo.columns).map { _ in Reel(rowCount: gameInfo.rows, symbolSet: gameInfo.symbolSet) }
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
        lastWinTier = nil
        scatterCount = 0

        // Randomize all reels
        for i in 0..<reels.count {
            reels[i].randomize(symbolSet: gameInfo.symbolSet)
        }

        // Staggered reel stops with async Task
        Task { @MainActor in
            // Use Quick Spin timing if enabled
            let baseDelay: UInt64 = UInt64(spinDuration * 1_000_000_000)
            let reelDelay: UInt64 = UInt64(reelStaggerDelay * 1_000_000_000)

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

        // Calculate payout using game-specific payline patterns
        let (totalWin, positions, scatter) = payoutCalculator.calculatePayout(grid: grid, bet: currentBet, patterns: gameInfo.paylinePatterns)

        // Store results
        scatterCount = scatter
        lastWinAmount = totalWin
        winningPositions = positions

        // Classify win tier
        lastWinTier = WinTier.classify(winAmount: totalWin, bet: currentBet)

        // Apply winnings if any
        if totalWin > 0 {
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
