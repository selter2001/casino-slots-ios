import SwiftUI

struct ReelView: View {
    let reel: Reel
    let isSpinning: Bool
    let winningRows: Set<Int>

    @State private var bounceOffset: CGFloat = 0
    @State private var displaySymbols: [Symbol] = []
    @State private var spinTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: Theme.reelSpacing) {
            ForEach(Array(shownSymbols.enumerated()), id: \.offset) { index, symbol in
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
        .onChange(of: isSpinning) { _, spinning in
            if spinning {
                startSpinning()
            } else {
                stopSpinning()
            }
        }
    }

    private var shownSymbols: [Symbol] {
        displaySymbols.isEmpty ? reel.symbols : displaySymbols
    }

    private func startSpinning() {
        spinTask?.cancel()
        spinTask = Task { @MainActor in
            while !Task.isCancelled {
                displaySymbols = Symbol.random(count: reel.symbols.count)
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
    }

    private func stopSpinning() {
        spinTask?.cancel()
        spinTask = nil
        displaySymbols = []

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
