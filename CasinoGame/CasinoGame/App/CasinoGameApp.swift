import SwiftUI

@main
struct CasinoGameApp: App {
    @State private var navigationPath: [Route] = []
    @State private var coinBalance = CoinBalance()
    @State private var streakManager = StreakManager()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigationPath) {
                LobbyView(balance: coinBalance, navigationPath: $navigationPath, streakManager: streakManager)
                    .navigationDestination(for: Route.self) { route in
                        switch route {
                        case .slotGame(let gameId):
                            if let gameInfo = GameInfo.allGames.first(where: { $0.id == gameId }) {
                                SlotGameView(gameInfo: gameInfo, balance: coinBalance)
                            }
                        case .info:
                            InfoView()
                        }
                    }
            }
            .preferredColorScheme(.dark)
        }
    }
}
