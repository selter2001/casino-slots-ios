import SwiftUI

enum Theme {
    // Colors
    static let background = Color(hex: "#001d3d")
    static let backgroundLight = Color(hex: "#003566")
    static let gold = Color(hex: "#ffd60a")
    static let goldDark = Color(hex: "#e8a800")
    static let accent = Color(hex: "#ff6b00")
    static let winGlow = Color(hex: "#00ff88")

    // Gradients
    static let buttonGradient = LinearGradient(
        colors: [gold, accent],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Typography
    static let titleFont = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let balanceFont = Font.system(.title3, design: .monospaced, weight: .semibold)
    static let bodyFont = Font.system(.body, design: .rounded)

    // Layout
    static let cornerRadius: CGFloat = 16
    static let symbolSize: CGFloat = 50
    static let reelSpacing: CGFloat = 4
}

// Color extension for hex initialization
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (24-bit)
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
