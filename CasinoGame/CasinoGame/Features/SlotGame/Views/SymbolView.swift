import SwiftUI

struct SymbolView: View {
    let symbol: Symbol
    var symbolSize: CGFloat = Theme.symbolSize
    var isWinning: Bool = false

    @State private var winPulse = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: symbol.sfSymbolName)
                .resizable()
                .scaledToFit()
                .frame(width: symbolSize, height: symbolSize)
                .foregroundStyle(symbol.color)
                .symbolRenderingMode(.hierarchical)
                .scaleEffect(winPulse ? 1.2 : 1.0)
                .shadow(color: isWinning ? Theme.winGlow : .clear, radius: isWinning ? 12 : 0)
                .shadow(color: isWinning ? symbol.color.opacity(0.6) : .clear, radius: isWinning ? 8 : 0)
                .brightness(isWinning ? 0.2 : 0)

            // Badge overlay for Wild and Scatter symbols
            if symbol.type == .wild {
                Text("W")
                    .font(.system(size: symbolSize * 0.2, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(symbolSize * 0.05)
                    .background(
                        Circle()
                            .fill(.yellow.opacity(0.9))
                    )
                    .offset(x: symbolSize * 0.15, y: -symbolSize * 0.15)
            } else if symbol.type == .scatter {
                Image(systemName: "sparkle")
                    .font(.system(size: symbolSize * 0.25, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(symbolSize * 0.04)
                    .background(
                        Circle()
                            .fill(.cyan.opacity(0.9))
                    )
                    .offset(x: symbolSize * 0.15, y: -symbolSize * 0.15)
            }
        }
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
