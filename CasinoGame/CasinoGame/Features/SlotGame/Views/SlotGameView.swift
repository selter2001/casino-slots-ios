import SwiftUI

struct SlotGameView: View {
    let gameInfo: GameInfo
    let balance: CoinBalance

    var body: some View {
        Text("Slot Game Placeholder")
            .font(.largeTitle)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background.ignoresSafeArea())
    }
}
