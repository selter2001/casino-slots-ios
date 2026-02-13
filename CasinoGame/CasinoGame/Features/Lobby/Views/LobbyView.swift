import SwiftUI

struct LobbyView: View {
    let balance: CoinBalance
    @Binding var navigationPath: [Route]
    let streakManager: StreakManager

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("Casino")
                        .font(Theme.titleFont)
                        .foregroundStyle(Theme.gold)

                    Spacer()

                    CoinBalanceView(coins: balance.coins)

                    Button {
                        navigationPath.append(.info)
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.title2)
                            .foregroundStyle(Theme.gold)
                    }
                }
                .padding(.horizontal)
                .padding(.top)

                // Daily bonus
                DailyBonusView(balance: balance, streakManager: streakManager)
                    .padding(.horizontal)

                // Streak progress
                StreakProgressView(streakManager: streakManager)
                    .padding(.horizontal)

                // Game cards grid
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 16) {
                    ForEach(GameInfo.allGames) { game in
                        GameCardView(game: game)
                            .onTapGesture {
                                navigationPath.append(.slotGame(gameId: game.id))
                            }
                    }
                }
                .padding(.horizontal)

                // Disclaimer footer
                Text(Theme.disclaimerText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }
}
