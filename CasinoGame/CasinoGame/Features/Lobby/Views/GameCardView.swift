import SwiftUI

struct GameCardView: View {
    let game: GameInfo

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: game.iconName)
                .font(.system(size: 50))
                .foregroundStyle(game.accentColor)
                .symbolRenderingMode(.hierarchical)

            VStack(spacing: 4) {
                Text(game.name)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(game.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)

                HStack(spacing: 8) {
                    // Grid size badge
                    Text("\(game.columns)x\(game.rows)")
                        .font(.caption2)
                        .foregroundStyle(game.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(game.accentColor.opacity(0.15))
                        )

                    // Payline count badge
                    Text("\(game.paylineCount) Lines")
                        .font(.caption2)
                        .foregroundStyle(game.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(game.accentColor.opacity(0.15))
                        )
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Theme.backgroundLight.opacity(0.8),
                            game.accentColor.opacity(0.15)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .stroke(game.accentColor.opacity(0.4), lineWidth: 1.5)
                )
        )
        .shadow(color: game.accentColor.opacity(0.2), radius: 8, y: 4)
    }
}
