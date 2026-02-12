import SwiftUI

enum WinTier: CaseIterable {
    case small
    case big
    case mega
    case jackpot

    // Classify a win based on win-to-bet ratio
    static func classify(winAmount: Int, bet: Int) -> WinTier? {
        guard winAmount > 0, bet > 0 else { return nil }

        let ratio = winAmount / bet

        switch ratio {
        case 0..<10:
            return .small
        case 10..<50:
            return .big
        case 50..<200:
            return .mega
        default: // >= 200
            return .jackpot
        }
    }

    // Number of particles for celebration VFX
    var particleCount: Int {
        switch self {
        case .small: return 30
        case .big: return 60
        case .mega: return 100
        case .jackpot: return 150
        }
    }

    // Duration of celebration animation
    var celebrationDuration: TimeInterval {
        switch self {
        case .small: return 1.0
        case .big: return 2.0
        case .mega: return 3.5
        case .jackpot: return 5.0
        }
    }

    // Display text for win tier
    var displayName: String {
        switch self {
        case .small: return "WIN"
        case .big: return "BIG WIN"
        case .mega: return "MEGA WIN"
        case .jackpot: return "JACKPOT"
        }
    }

    // Haptic feedback intensity (0.0-1.0)
    var hapticIntensity: CGFloat {
        switch self {
        case .small: return 0.4
        case .big: return 0.6
        case .mega: return 0.8
        case .jackpot: return 1.0
        }
    }
}
