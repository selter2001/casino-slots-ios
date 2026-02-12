import SwiftUI

struct ReelView: View {
    let reel: Reel
    let isSpinning: Bool
    let winningRows: Set<Int>

    @State private var spinOffset: CGFloat = 0
    @State private var displayedSymbols: [Symbol]?

    private var symbols: [Symbol] {
        displayedSymbols ?? reel.symbols
    }

    var body: some View {
        VStack(spacing: Theme.reelSpacing) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { index, symbol in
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
        .offset(y: spinOffset)
        .blur(radius: isSpinning ? 5 : 0)
        .animation(.spring(response: 0.35, dampingFraction: 0.5), value: isSpinning)
        .onChange(of: isSpinning) { _, spinning in
            if spinning {
                startSpinCycling()
            } else {
                stopSpinCycling()
            }
        }
    }

    private func startSpinCycling() {
        // Rapidly cycle random symbols during spin
        func cycle() {
            guard isSpinning else { return }
            displayedSymbols = Symbol.random(count: reel.symbols.count)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                cycle()
            }
        }
        cycle()
    }

    private func stopSpinCycling() {
        // Show final reel symbols with a bounce
        displayedSymbols = nil
        withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
            spinOffset = -8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                spinOffset = 0
            }
        }
    }
}
