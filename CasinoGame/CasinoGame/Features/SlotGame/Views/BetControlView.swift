import SwiftUI

struct BetControlView: View {
    @Binding var currentBet: Int
    let minBet: Int
    let maxBet: Int
    let isEnabled: Bool

    var body: some View {
        HStack(spacing: 24) {
            Button {
                if currentBet > minBet {
                    currentBet = max(minBet, currentBet - 10)
                    HapticManager.shared.betChange()
                }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(currentBet <= minBet || !isEnabled ? .gray : Theme.gold)
            }
            .disabled(currentBet <= minBet || !isEnabled)

            VStack(spacing: 4) {
                Text("BET")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("\(currentBet)")
                    .font(Theme.balanceFont)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(.white)
            }

            Button {
                if currentBet < maxBet {
                    currentBet = min(maxBet, currentBet + 10)
                    HapticManager.shared.betChange()
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(currentBet >= maxBet || !isEnabled ? .gray : Theme.gold)
            }
            .disabled(currentBet >= maxBet || !isEnabled)
        }
        .sensoryFeedback(.selection, trigger: currentBet)
    }
}
