import SwiftUI

struct ReelView: View {
    let reel: Reel
    let isSpinning: Bool
    let winningRows: Set<Int>

    @State private var bounceOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: Theme.reelSpacing) {
            ForEach(Array(reel.symbols.enumerated()), id: \.offset) { index, symbol in
                SymbolView(
                    symbol: symbol,
                    isWinning: !isSpinning && winningRows.contains(index)
                )
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.backgroundLight.opacity(0.3))
        )
        .offset(y: bounceOffset)
        .blur(radius: isSpinning ? 10 : 0)
        .opacity(isSpinning ? 0.6 : 1.0)
        .scaleEffect(y: isSpinning ? 1.15 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.55), value: isSpinning)
        .onChange(of: isSpinning) { _, spinning in
            if !spinning {
                // Bounce down then settle when reel stops
                withAnimation(.spring(response: 0.15, dampingFraction: 0.25)) {
                    bounceOffset = -12
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        bounceOffset = 0
                    }
                }
            }
        }
    }
}
