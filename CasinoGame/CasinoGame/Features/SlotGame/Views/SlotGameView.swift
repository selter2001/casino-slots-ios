import SwiftUI

struct SlotGameView: View {
    let gameInfo: GameInfo
    let balance: CoinBalance

    @State private var machine: SlotMachine

    init(gameInfo: GameInfo, balance: CoinBalance) {
        self.gameInfo = gameInfo
        self.balance = balance
        _machine = State(initialValue: SlotMachine(gameInfo: gameInfo))
    }

    var body: some View {
        VStack(spacing: 20) {
            // Top bar
            HStack {
                Text(gameInfo.name)
                    .font(.headline)
                    .foregroundStyle(.white)

                Spacer()

                CoinBalanceView(coins: balance.coins)
            }
            .padding(.horizontal)

            Spacer()

            // Win display
            if machine.lastWinAmount > 0 {
                Text("WIN \(formattedWinAmount)!")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.winGlow)
                    .contentTransition(.numericText())
                    .shadow(color: Theme.winGlow.opacity(0.5), radius: 10)
            } else {
                Text(" ")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
            }

            // Reel grid
            ReelGridView(machine: machine)
                .padding(.horizontal)

            Spacer()

            // Bet controls
            BetControlView(
                currentBet: $machine.currentBet,
                minBet: gameInfo.minBet,
                maxBet: gameInfo.maxBet,
                isEnabled: !machine.isSpinning
            )

            // Spin button
            SpinButton(
                isEnabled: !machine.isSpinning && balance.canAfford(machine.currentBet),
                isSpinning: machine.isSpinning
            ) {
                machine.spin(balance: balance)
            }
            .padding(.bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: machine.lastWinAmount) { old, new in
            if new > 0 {
                if new > machine.currentBet * 10 {
                    HapticManager.shared.bigWin()
                } else {
                    HapticManager.shared.win()
                }
            }
        }
    }

    private var formattedWinAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: machine.lastWinAmount)) ?? "\(machine.lastWinAmount)"
    }
}
