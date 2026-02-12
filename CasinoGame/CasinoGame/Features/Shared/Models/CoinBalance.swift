import Foundation

@Observable
class CoinBalance {
    var coins: Int {
        didSet {
            save()
        }
    }

    private let storageKey = "coinBalance"
    private let defaultBalance = 10_000

    // Daily bonus
    private let dailyBonusBase = 500
    private var lastDailyBonusDate: Date?

    // Rescue coins
    private let rescueAmount = 250
    private var lastRescueDate: Date?

    init() {
        let storedBalance = UserDefaults.standard.integer(forKey: storageKey)
        self.coins = storedBalance > 0 ? storedBalance : defaultBalance

        // Load daily bonus date
        if let bonusTimestamp = UserDefaults.standard.object(forKey: "lastDailyBonusDate") as? Double {
            lastDailyBonusDate = Date(timeIntervalSinceReferenceDate: bonusTimestamp)
        }

        // Load rescue date
        if let rescueTimestamp = UserDefaults.standard.object(forKey: "lastRescueDate") as? Double {
            lastRescueDate = Date(timeIntervalSinceReferenceDate: rescueTimestamp)
        }
    }

    func canAfford(_ bet: Int) -> Bool {
        return coins >= bet
    }

    func placeBet(_ amount: Int) {
        coins -= amount
    }

    func addWinnings(_ amount: Int) {
        coins += amount
    }

    private func save() {
        UserDefaults.standard.set(coins, forKey: storageKey)
    }

    // MARK: - Daily Bonus

    func canClaimDailyBonus() -> Bool {
        guard let lastBonusDate = lastDailyBonusDate else {
            return true // Never claimed
        }
        return !Calendar.current.isDateInToday(lastBonusDate)
    }

    func claimDailyBonus(streakMultiplier: Double = 1.0) -> Int? {
        guard canClaimDailyBonus() else {
            return nil
        }

        let amount = Int(Double(dailyBonusBase) * streakMultiplier)
        coins += amount
        lastDailyBonusDate = Date()
        saveBonusDate()

        return amount
    }

    var nextBonusDate: Date? {
        if canClaimDailyBonus() {
            return nil // Available now
        }

        guard let lastBonusDate = lastDailyBonusDate else {
            return nil
        }

        // Calculate next midnight
        let nextDay = Calendar.current.date(byAdding: .day, value: 1, to: lastBonusDate)!
        return Calendar.current.startOfDay(for: nextDay)
    }

    private func saveBonusDate() {
        if let date = lastDailyBonusDate {
            UserDefaults.standard.set(date.timeIntervalSinceReferenceDate, forKey: "lastDailyBonusDate")
        }
    }

    // MARK: - Rescue Coins

    func checkAndTriggerRescue() -> Int? {
        guard coins == 0 else {
            return nil
        }

        // Check daily cooldown
        if let lastRescue = lastRescueDate, Calendar.current.isDateInToday(lastRescue) {
            return nil // Already rescued today
        }

        coins += rescueAmount
        lastRescueDate = Date()
        saveRescueDate()

        return rescueAmount
    }

    private func saveRescueDate() {
        if let date = lastRescueDate {
            UserDefaults.standard.set(date.timeIntervalSinceReferenceDate, forKey: "lastRescueDate")
        }
    }
}
