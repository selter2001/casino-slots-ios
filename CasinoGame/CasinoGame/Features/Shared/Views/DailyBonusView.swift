import SwiftUI

struct DailyBonusView: View {
    let balance: CoinBalance
    let streakManager: StreakManager

    @State private var timeRemaining: TimeInterval = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var bonusAmount: Int {
        Int(Double(500) * streakManager.streakMultiplier)
    }

    var body: some View {
        Group {
            if balance.canClaimDailyBonus() {
                claimableView
            } else {
                countdownView
            }
        }
        .onAppear {
            updateTimeRemaining()
        }
        .onReceive(timer) { _ in
            updateTimeRemaining()
        }
    }

    private var claimableView: some View {
        VStack(spacing: 12) {
            Image(systemName: "gift.fill")
                .font(.system(size: 40))
                .foregroundStyle(Theme.gold)

            Text("Daily Bonus")
                .font(Theme.bodyFont)
                .foregroundStyle(.white)

            Text("+\(bonusAmount) coins")
                .font(Theme.balanceFont)
                .foregroundStyle(Theme.winGlow)

            if streakManager.streakMultiplier > 1.0 {
                Text("\(String(format: "%.0f", streakManager.streakMultiplier))x Streak Bonus!")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.gold)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.backgroundLight)
        .cornerRadius(Theme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(Theme.gold, lineWidth: 1)
        )
        .onTapGesture {
            claimBonus()
        }
    }

    private var countdownView: some View {
        VStack(spacing: 8) {
            Image(systemName: "clock.fill")
                .font(.system(size: 24))
                .foregroundStyle(.gray)

            Text("Next bonus in:")
                .font(Theme.bodyFont)
                .foregroundStyle(.gray)

            Text(formattedTimeRemaining)
                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Theme.backgroundLight)
        .cornerRadius(Theme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
        )
        .opacity(0.7)
    }

    private var formattedTimeRemaining: String {
        guard timeRemaining > 0 else { return "Ready!" }

        let hours = Int(timeRemaining) / 3600
        let minutes = (Int(timeRemaining) % 3600) / 60

        return "\(hours)h \(String(format: "%02d", minutes))m"
    }

    private func updateTimeRemaining() {
        if let nextBonus = balance.nextBonusDate {
            timeRemaining = nextBonus.timeIntervalSinceNow
        } else {
            timeRemaining = 0
        }
    }

    private func claimBonus() {
        _ = balance.claimDailyBonus(streakMultiplier: streakManager.streakMultiplier)
        streakManager.recordLogin()
        HapticManager.shared.celebrateWin(tier: .big)
        SoundManager.shared.celebrateWin(tier: .big)
    }
}
