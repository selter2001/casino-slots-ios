import SwiftUI

struct CoinBalanceView: View {
    let coins: Int

    private static let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter
    }()

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "dollarsign.circle.fill")
                .font(Theme.balanceFont)
                .foregroundStyle(Theme.gold)

            Text(formattedCoins)
                .font(Theme.balanceFont)
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(.white)
        }
        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
        .animation(.spring(duration: 0.3), value: coins)
    }

    private var formattedCoins: String {
        Self.numberFormatter.string(from: NSNumber(value: coins)) ?? "\(coins)"
    }
}
