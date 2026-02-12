import SwiftUI

struct SymbolView: View {
    let symbol: Symbol
    var isWinning: Bool = false

    @State private var winPulse = false

    var body: some View {
        Image(systemName: symbol.sfSymbolName)
            .resizable()
            .scaledToFit()
            .frame(width: Theme.symbolSize, height: Theme.symbolSize)
            .foregroundStyle(symbol.color)
            .symbolRenderingMode(.hierarchical)
            .scaleEffect(winPulse ? 1.2 : 1.0)
            .shadow(color: isWinning ? Theme.winGlow : .clear, radius: isWinning ? 12 : 0)
            .shadow(color: isWinning ? symbol.color.opacity(0.6) : .clear, radius: isWinning ? 8 : 0)
            .brightness(isWinning ? 0.2 : 0)
            .onChange(of: isWinning) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.4).repeatForever(autoreverses: true)) {
                        winPulse = true
                    }
                } else {
                    withAnimation(.easeOut(duration: 0.2)) {
                        winPulse = false
                    }
                }
            }
    }
}
