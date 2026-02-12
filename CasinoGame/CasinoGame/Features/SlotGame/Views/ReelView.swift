import SwiftUI

struct ReelView: View {
    let reel: Reel
    let isSpinning: Bool
    let winningRows: Set<Int>

    var body: some View {
        VStack(spacing: Theme.reelSpacing) {
            ForEach(Array(reel.symbols.enumerated()), id: \.element.id) { index, symbol in
                SymbolView(symbol: symbol, isWinning: winningRows.contains(index))
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.backgroundLight.opacity(0.3))
        )
        .blur(radius: isSpinning ? 4 : 0)
        .offset(y: isSpinning ? -20 : 0)
        .animation(.easeInOut(duration: 0.15).repeatForever(autoreverses: true), value: isSpinning)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isSpinning)
    }
}
