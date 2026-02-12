import SwiftUI

struct SlotGameView: View {
    let gameInfo: GameInfo
    let balance: CoinBalance

    @State private var machine: SlotMachine
    @State private var showWinOverlay = false

    private static let numberFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        return f
    }()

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
            ZStack {
                if machine.lastWinAmount > 0 && !machine.isSpinning {
                    VStack(spacing: 4) {
                        Text("WIN")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.gold)

                        Text(Self.numberFormatter.string(from: NSNumber(value: machine.lastWinAmount)) ?? "\(machine.lastWinAmount)")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundStyle(Theme.winGlow)
                            .contentTransition(.numericText())
                            .shadow(color: Theme.winGlow.opacity(0.6), radius: 16)
                            .shadow(color: Theme.winGlow.opacity(0.3), radius: 32)
                    }
                    .transition(.scale.combined(with: .opacity))
                } else {
                    Text(" ")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: machine.lastWinAmount)
            .frame(height: 70)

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
                    SoundManager.shared.bigWin()
                } else {
                    HapticManager.shared.win()
                    SoundManager.shared.win()
                }
            }
        }
    }
}
