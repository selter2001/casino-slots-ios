import SwiftUI

struct ReelGridView: View {
    let machine: SlotMachine

    @State private var reelSpinning: [Bool] = []

    var body: some View {
        HStack(spacing: Theme.reelSpacing + 2) {
            ForEach(Array(machine.reels.enumerated()), id: \.offset) { index, reel in
                let winningRows = winningRowsForColumn(index)
                let isThisReelSpinning = index < reelSpinning.count ? reelSpinning[index] : false

                ReelView(
                    reel: reel,
                    isSpinning: isThisReelSpinning,
                    winningRows: winningRows,
                    quickSpin: machine.quickSpinEnabled,
                    rowCount: machine.gameInfo.rows,
                    symbolSet: machine.gameInfo.symbolSet
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.backgroundLight.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
                )
        )
        .onChange(of: machine.isSpinning) { old, new in
            if new {
                // All reels start spinning at once
                withAnimation(.easeIn(duration: 0.2)) {
                    reelSpinning = Array(repeating: true, count: machine.reels.count)
                }
            } else {
                // Stagger the visual stop left-to-right
                let staggerDelay = machine.quickSpinEnabled ? 0.12 : 0.25
                for index in machine.reels.indices {
                    let delay = Double(index) * staggerDelay

                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                            if index < reelSpinning.count {
                                reelSpinning[index] = false
                            }
                        }
                        HapticManager.shared.reelStop()
                        SoundManager.shared.reelStop()
                    }
                }
            }
        }
        .onAppear {
            reelSpinning = Array(repeating: false, count: machine.reels.count)
        }
    }

    private func winningRowsForColumn(_ column: Int) -> Set<Int> {
        var rows = Set<Int>()
        for position in machine.winningPositions {
            if position.column == column {
                rows.insert(position.row)
            }
        }
        return rows
    }
}
