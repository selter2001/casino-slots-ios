import Foundation

@Observable
class StreakManager {
    private(set) var currentStreak: Int = 0
    private var lastLoginDate: Date?
    private let dateProvider: DateProviding

    private struct StreakData: Codable {
        let length: Int
        let lastDate: Date?
    }

    private let storageKey = "loginStreak"

    init(dateProvider: DateProviding = SystemDateProvider()) {
        self.dateProvider = dateProvider
        loadStreak()
    }

    func recordLogin() {
        let now = dateProvider.now()

        // First login ever
        if lastLoginDate == nil {
            currentStreak = 1
            lastLoginDate = now
            saveStreak()
            return
        }

        // Already logged in today - no-op
        if Calendar.current.isDateInToday(lastLoginDate!) {
            return
        }

        // Check if last login was yesterday
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let wasYesterday = Calendar.current.isDate(lastLoginDate!, inSameDayAs: yesterday)

        if wasYesterday {
            // Streak continues
            currentStreak += 1
        } else {
            // Streak broken - reset
            currentStreak = 1
        }

        lastLoginDate = now
        saveStreak()
    }

    var streakMultiplier: Double {
        switch currentStreak {
        case 3..<7:
            return 2.0
        case 7..<14:
            return 3.0
        case 14...:
            return 5.0
        default:
            return 1.0
        }
    }

    var nextMilestone: (days: Int, multiplier: Double)? {
        if currentStreak < 3 {
            return (3, 2.0)
        } else if currentStreak < 7 {
            return (7, 3.0)
        } else if currentStreak < 14 {
            return (14, 5.0)
        } else {
            return nil // Already at max
        }
    }

    private func loadStreak() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let streakData = try? JSONDecoder().decode(StreakData.self, from: data) else {
            return
        }

        currentStreak = streakData.length
        lastLoginDate = streakData.lastDate
    }

    private func saveStreak() {
        let streakData = StreakData(length: currentStreak, lastDate: lastLoginDate)
        if let encoded = try? JSONEncoder().encode(streakData) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
}
