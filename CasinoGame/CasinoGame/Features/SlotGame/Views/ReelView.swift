import SwiftUI

struct ReelView: View {
    let reel: Reel
    let isSpinning: Bool
    let winningRows: Set<Int>

    private let cellHeight: CGFloat = Theme.symbolSize + Theme.reelSpacing
    private let visibleHeight: CGFloat = Theme.symbolSize * 3 + Theme.reelSpacing * 2
    private let spinSpeed: CGFloat = 1500
    private let stopDuration: TimeInterval = 0.6
    private let stopExtra = 4

    @State private var phase: SpinPhase = .idle
    @State private var spinStart: Date = .now
    @State private var stopStart: Date = .now
    @State private var stopFromPos: CGFloat = 0
    @State private var stopToPos: CGFloat = 0
    @State private var landingStrip: [Symbol] = []
    @State private var bounceOffset: CGFloat = 0

    private enum SpinPhase {
        case idle, spinning, stopping
    }

    var body: some View {
        TimelineView(.animation(paused: phase == .idle)) { ctx in
            reelStrip(at: ctx.date)
        }
        .frame(height: visibleHeight, alignment: .top)
        .clipped()
        .mask(reelMask)
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.backgroundLight.opacity(0.3))
        )
        .offset(y: bounceOffset)
        .onChange(of: isSpinning) { _, spinning in
            if spinning {
                bounceOffset = 0
                spinStart = .now
                phase = .spinning
            } else {
                beginStop()
            }
        }
    }

    // MARK: - Gradient mask for slot window edges

    private var reelMask: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.white.opacity(0), .white],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 10)
            Rectangle().fill(.white)
            LinearGradient(colors: [.white, .white.opacity(0)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 10)
        }
    }

    // MARK: - Unified strip renderer

    private func reelStrip(at date: Date) -> some View {
        let (symbols, yOffset) = layoutData(at: date)

        if phase == .stopping {
            let elapsed = date.timeIntervalSince(stopStart)
            if elapsed >= stopDuration {
                DispatchQueue.main.async { finishStop() }
            }
        }

        return VStack(spacing: Theme.reelSpacing) {
            ForEach(0..<4, id: \.self) { i in
                if i < symbols.count {
                    SymbolView(
                        symbol: symbols[i],
                        isWinning: phase == .idle && i < reel.symbols.count && winningRows.contains(i)
                    )
                }
            }
        }
        .offset(y: yOffset)
    }

    // MARK: - Layout data per phase

    private func layoutData(at date: Date) -> (symbols: [Symbol], offset: CGFloat) {
        switch phase {
        case .idle:
            var syms = reel.symbols
            syms.append(Symbol.allSymbols[0])
            return (syms, 0)

        case .spinning:
            let allSyms = Symbol.allSymbols
            let cycleHeight = cellHeight * CGFloat(allSyms.count)
            let pos = CGFloat(date.timeIntervalSince(spinStart)) * spinSpeed
            let normPos = ((pos.truncatingRemainder(dividingBy: cycleHeight)) + cycleHeight)
                .truncatingRemainder(dividingBy: cycleHeight)
            let topIdx = Int(floor(normPos / cellHeight))
            let frac = normPos - CGFloat(topIdx) * cellHeight
            let symbols = (0..<4).map { i in allSyms[(topIdx + i) % allSyms.count] }
            return (symbols, -frac)

        case .stopping:
            let elapsed = CGFloat(date.timeIntervalSince(stopStart))
            let progress = min(elapsed / CGFloat(stopDuration), 1.0)
            let eased = 1 - pow(1 - progress, 3)
            let pos = stopFromPos + (stopToPos - stopFromPos) * eased
            let topIdx = max(0, min(Int(floor(pos / cellHeight)), landingStrip.count - 4))
            let frac = pos - CGFloat(topIdx) * cellHeight
            let symbols = (0..<4).map { i in
                let idx = topIdx + i
                return idx < landingStrip.count ? landingStrip[idx] : Symbol.allSymbols[0]
            }
            return (symbols, -frac)
        }
    }

    // MARK: - Stop transition

    private func beginStop() {
        let now = Date.now
        let allSyms = Symbol.allSymbols
        let cycleHeight = cellHeight * CGFloat(allSyms.count)
        let pos = CGFloat(now.timeIntervalSince(spinStart)) * spinSpeed
        let normPos = ((pos.truncatingRemainder(dividingBy: cycleHeight)) + cycleHeight)
            .truncatingRemainder(dividingBy: cycleHeight)
        let topIdx = Int(floor(normPos / cellHeight))
        let frac = normPos - CGFloat(topIdx) * cellHeight

        var strip: [Symbol] = []
        for i in 0..<4 {
            strip.append(allSyms[(topIdx + i) % allSyms.count])
        }
        for _ in 0..<stopExtra {
            strip.append(allSyms.randomElement()!)
        }
        strip.append(contentsOf: reel.symbols)
        strip.append(allSyms.randomElement()!)

        landingStrip = strip
        stopFromPos = frac
        stopToPos = CGFloat(4 + stopExtra) * cellHeight
        stopStart = now
        phase = .stopping
    }

    private func finishStop() {
        guard phase == .stopping else { return }
        phase = .idle
        landingStrip = []

        withAnimation(.spring(response: 0.12, dampingFraction: 0.3)) {
            bounceOffset = -8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                bounceOffset = 0
            }
        }
    }
}
