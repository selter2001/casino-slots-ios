import SwiftUI

struct ReelGridView: View {
    let machine: SlotMachine

    @State private var reelSpinning: [Bool] = []

    var body: some View {
        HStack(spacing: Theme.reelSpacing) {
            ForEach(Array(machine.reels.enumerated()), id: \.offset) { index, reel in
                let winningRows = winningRowsForColumn(index)
                let isThisReelSpinning = index < reelSpinning.count ? reelSpinning[index] : false

                ReelView(
                    reel: reel,
                    isSpinning: isThisReelSpinning,
                    winningRows: winningRows
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.backgroundLight.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .stroke(Theme.gold.opacity(0.2), lineWidth: 1)
                )
        )
        .onChange(of: machine.isSpinning) { old, new in
            if new {
                // Started spinning - set all reels to spinning
                reelSpinning = Array(repeating: true, count: machine.reels.count)
            } else {
                // Finished spinning - stagger the visual stop
                for index in machine.reels.indices {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6).delay(Double(index) * 0.2)) {
                        reelSpinning[index] = false
                    }
                }

                // Trigger haptic for each reel stop
                for index in machine.reels.indices {
                    Task {
                        try? await Task.sleep(for: .seconds(Double(index) * 0.2))
                        HapticManager.shared.reelStop()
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
