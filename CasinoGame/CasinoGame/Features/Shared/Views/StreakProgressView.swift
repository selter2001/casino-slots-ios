import SwiftUI

struct StreakProgressView: View {
    let streakManager: StreakManager

    private var progress: Double {
        guard let milestone = streakManager.nextMilestone else {
            return 1.0 // At max
        }
        return Double(streakManager.currentStreak) / Double(milestone.days)
    }

    private var isAtMax: Bool {
        streakManager.currentStreak >= 14
    }

    var body: some View {
        VStack(spacing: 12) {
            // Streak header with flame icon
            HStack(spacing: 8) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(streakManager.currentStreak >= 3 ? .orange : .gray)

                Text("Day \(streakManager.currentStreak)")
                    .font(Theme.bodyFont)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Spacer()

                // Current multiplier badge
                Text("\(String(format: "%.0f", streakManager.streakMultiplier))x")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(streakManager.streakMultiplier > 1.0 ? Theme.gold : Color.gray)
                    )
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Theme.backgroundLight)
                        .frame(height: 8)

                    // Fill
                    Capsule()
                        .fill(Theme.gold)
                        .frame(width: geometry.size.width * progress, height: 8)
                }
            }
            .frame(height: 8)

            // Milestone markers
            HStack(spacing: 0) {
                milestoneMarker(day: 3, multiplier: 2, isPassed: streakManager.currentStreak >= 3)
                Spacer()
                milestoneMarker(day: 7, multiplier: 3, isPassed: streakManager.currentStreak >= 7)
                Spacer()
                milestoneMarker(day: 14, multiplier: 5, isPassed: streakManager.currentStreak >= 14)
            }

            if isAtMax {
                Text("5x MAX")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.gold)
            }
        }
        .padding()
        .background(Theme.backgroundLight)
        .cornerRadius(Theme.cornerRadius)
    }

    private func milestoneMarker(day: Int, multiplier: Int, isPassed: Bool) -> some View {
        Text("\(day)d (\(multiplier)x)")
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(isPassed ? Theme.gold : .gray)
    }
}
