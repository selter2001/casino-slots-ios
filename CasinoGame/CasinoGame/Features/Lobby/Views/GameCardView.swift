import SwiftUI

struct GameCardView: View {
    let game: GameInfo

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: game.iconName)
                .font(.system(size: 50))
                .foregroundStyle(Theme.gold)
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

                HStack(spacing: 4) {
                    Text("\(game.columns)x\(game.rows)")
                        .font(.caption2)
                        .foregroundStyle(Theme.gold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Theme.backgroundLight)
                        )
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.backgroundLight.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: Theme.gold.opacity(0.1), radius: 8, y: 4)
    }
}
