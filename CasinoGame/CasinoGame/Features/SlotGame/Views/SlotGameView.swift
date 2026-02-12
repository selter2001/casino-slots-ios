import SwiftUI

struct SlotGameView: View {
    let gameInfo: GameInfo
    let balance: CoinBalance

    @State private var machine: SlotMachine
    @State private var showWinOverlay = false
    @State private var showCelebration = false
    @State private var showPaylines = false
    @State private var showRescueAlert = false
    @State private var rescueAmount: Int = 0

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

                // Quick Spin toggle
                Button {
                    if !machine.isSpinning {
                        machine.quickSpinEnabled.toggle()
                    }
                } label: {
                    Image(systemName: machine.quickSpinEnabled ? "bolt.fill" : "bolt")
                        .font(.system(size: 20))
                        .foregroundStyle(machine.quickSpinEnabled ? Theme.gold : .gray)
                }
                .disabled(machine.isSpinning)
                .opacity(machine.isSpinning ? 0.5 : 1.0)

                CoinBalanceView(coins: balance.coins)
            }
            .padding(.horizontal)

            Spacer()

            // Win display
            ZStack {
                if machine.lastWinAmount > 0 && !machine.isSpinning {
                    VStack(spacing: 4) {
                        Text(machine.lastWinTier?.displayName ?? "WIN")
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
                .overlay {
                    if showPaylines && !machine.winningPositions.isEmpty {
                        PaylineOverlayView(
                            winningPositions: machine.winningPositions,
                            rows: machine.gameInfo.rows,
                            columns: machine.gameInfo.columns,
                            gameAccentColor: machine.gameInfo.accentColor
                        )
                    }
                }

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
        .overlay {
            if showCelebration, let tier = machine.lastWinTier {
                WinCelebrationView(tier: tier, isActive: showCelebration) {
                    showCelebration = false
                }
            }
        }
        .alert("Rescue Coins!", isPresented: $showRescueAlert) {
            Button("Thanks!") { }
        } message: {
            Text("You're out of coins! Here's \(rescueAmount) coins to keep playing.")
        }
        .onChange(of: machine.isSpinning) { old, new in
            // Clear overlays when new spin starts
            if new {
                showPaylines = false
                showCelebration = false
            }

            // Check for rescue coins when spin stops
            if old == true && new == false {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if let amount = balance.checkAndTriggerRescue() {
                        rescueAmount = amount
                        showRescueAlert = true

                        // Trigger notification haptic for rescue
                        let notification = UINotificationFeedbackGenerator()
                        notification.notificationOccurred(.warning)
                    }
                }
            }
        }
        .onChange(of: machine.lastWinAmount) { old, new in
            if new > 0, let tier = machine.lastWinTier {
                // Trigger celebrations and overlays
                showPaylines = true
                showCelebration = true

                // Haptics and sound
                HapticManager.shared.celebrateWin(tier: tier)
                SoundManager.shared.celebrateWin(tier: tier)

                // Auto-hide paylines after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        showPaylines = false
                    }
                }
            }
        }
        .onChange(of: machine.scatterCount) { old, new in
            if new >= 3 {
                HapticManager.shared.scatterHit()
                SoundManager.shared.scatterHit()

                // Trigger a brief scatter celebration burst
                // Use .small tier for a quick burst effect
                showCelebration = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showCelebration = false
                }
            }
        }
    }
}
