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

    init() {
        let storedBalance = UserDefaults.standard.integer(forKey: storageKey)
        self.coins = storedBalance > 0 ? storedBalance : defaultBalance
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
}
