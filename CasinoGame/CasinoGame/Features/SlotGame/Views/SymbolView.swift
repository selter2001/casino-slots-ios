import SwiftUI

struct SymbolView: View {
    let symbol: Symbol
    var isWinning: Bool = false

    var body: some View {
        Image(systemName: symbol.sfSymbolName)
            .resizable()
            .scaledToFit()
            .frame(width: Theme.symbolSize, height: Theme.symbolSize)
            .foregroundStyle(symbol.color)
            .symbolRenderingMode(.hierarchical)
            .scaleEffect(isWinning ? 1.1 : 1.0)
            .shadow(color: isWinning ? Theme.winGlow : .clear, radius: isWinning ? 8 : 0)
            .animation(
                isWinning ? .easeInOut(duration: 0.5).repeatForever(autoreverses: true) : .default,
                value: isWinning
            )
    }
}
