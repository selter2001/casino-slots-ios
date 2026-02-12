import SwiftUI

struct LobbyView: View {
    let balance: CoinBalance
    @Binding var navigationPath: [Route]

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
                }
                .padding(.horizontal)
                .padding(.top)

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
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }
}
