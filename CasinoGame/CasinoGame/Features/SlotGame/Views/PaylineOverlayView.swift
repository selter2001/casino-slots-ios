import SwiftUI

struct PaylineOverlayView: View {
    let winningPositions: Set<WinPosition>
    let rows: Int
    let columns: Int
    let gameAccentColor: Color

    @State private var animationProgress: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                // Calculate cell dimensions
                let cellWidth = size.width / CGFloat(columns)
                let cellHeight = size.height / CGFloat(rows)

                // Group winning positions by row to find connected lines
                let lines = extractPaylines(from: winningPositions)

                for line in lines {
                    guard line.count >= 2 else { continue }

                    // Create path through winning positions
                    var path = Path()
                    let sortedLine = line.sorted { $0.column < $1.column }

                    // Start at the center of the first cell
                    let firstPos = sortedLine[0]
                    let startX = cellWidth * CGFloat(firstPos.column) + cellWidth / 2
                    let startY = cellHeight * CGFloat(firstPos.row) + cellHeight / 2
                    path.move(to: CGPoint(x: startX, y: startY))

                    // Draw line through each cell center
                    for i in 1..<sortedLine.count {
                        let pos = sortedLine[i]
                        let x = cellWidth * CGFloat(pos.column) + cellWidth / 2
                        let y = cellHeight * CGFloat(pos.row) + cellHeight / 2
                        path.addLine(to: CGPoint(x: x, y: y))
                    }

                    // Draw the path with neon glow effect
                    drawNeonPath(context: context, path: path)
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animationProgress = 1.0
            }
        }
    }

    private func drawNeonPath(context: GraphicsContext, path: Path) {
        // Trim path based on animation progress
        let trimmedPath = path.trimmedPath(from: 0, to: animationProgress)

        // Layer 1: Outer glow (largest, most transparent)
        context.stroke(
            trimmedPath,
            with: .color(gameAccentColor.opacity(0.4)),
            lineWidth: 20
        )
        context.drawLayer { layerContext in
            layerContext.addFilter(.blur(radius: 20))
            layerContext.stroke(
                trimmedPath,
                with: .color(gameAccentColor.opacity(0.4)),
                lineWidth: 20
            )
        }

        // Layer 2: Mid glow
        context.stroke(
            trimmedPath,
            with: .color(gameAccentColor.opacity(0.8)),
            lineWidth: 8
        )
        context.drawLayer { layerContext in
            layerContext.addFilter(.blur(radius: 8))
            layerContext.stroke(
                trimmedPath,
                with: .color(gameAccentColor.opacity(0.8)),
                lineWidth: 8
            )
        }

        // Layer 3: Core line (solid, bright)
        context.stroke(
            trimmedPath,
            with: .color(gameAccentColor),
            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        )
    }

    private func extractPaylines(from positions: Set<WinPosition>) -> [[WinPosition]] {
        // Convert positions to a grid for easier analysis
        var grid: [[Bool]] = Array(repeating: Array(repeating: false, count: columns), count: rows)
        for pos in positions {
            if pos.row < rows && pos.column < columns {
                grid[pos.row][pos.column] = true
            }
        }

        var lines: [[WinPosition]] = []

        // Extract horizontal lines (most common)
        for row in 0..<rows {
            var line: [WinPosition] = []
            for col in 0..<columns {
                if grid[row][col] {
                    line.append(WinPosition(column: col, row: row))
                } else if !line.isEmpty {
                    if line.count >= 2 {
                        lines.append(line)
                    }
                    line = []
                }
            }
            if line.count >= 2 {
                lines.append(line)
            }
        }

        // Extract diagonal lines for square grids
        if rows == columns {
            // Top-left to bottom-right diagonal
            var diagonal1: [WinPosition] = []
            for i in 0..<rows {
                if grid[i][i] {
                    diagonal1.append(WinPosition(column: i, row: i))
                }
            }
            if diagonal1.count >= 2 {
                lines.append(diagonal1)
            }

            // Top-right to bottom-left diagonal
            var diagonal2: [WinPosition] = []
            for i in 0..<rows {
                let col = columns - 1 - i
                if grid[i][col] {
                    diagonal2.append(WinPosition(column: col, row: i))
                }
            }
            if diagonal2.count >= 2 {
                lines.append(diagonal2)
            }
        }

        // Extract V-patterns for 5x3 grids
        if rows == 3 && columns == 5 {
            // V pattern: row indices 0,1,2,1,0
            let vPattern = [
                WinPosition(column: 0, row: 0),
                WinPosition(column: 1, row: 1),
                WinPosition(column: 2, row: 2),
                WinPosition(column: 3, row: 1),
                WinPosition(column: 4, row: 0)
            ]
            if vPattern.allSatisfy({ positions.contains($0) }) {
                lines.append(vPattern)
            }

            // Inverted V pattern: row indices 2,1,0,1,2
            let invertedV = [
                WinPosition(column: 0, row: 2),
                WinPosition(column: 1, row: 1),
                WinPosition(column: 2, row: 0),
                WinPosition(column: 3, row: 1),
                WinPosition(column: 4, row: 2)
            ]
            if invertedV.allSatisfy({ positions.contains($0) }) {
                lines.append(invertedV)
            }
        }

        return lines
    }
}
