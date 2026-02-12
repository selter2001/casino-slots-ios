import UIKit

class HapticManager {
    static let shared = HapticManager()

    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()

    private init() {}

    // Pre-warm all generators for reduced latency
    func prepare() {
        mediumImpact.prepare()
        heavyImpact.prepare()
        notification.prepare()
    }

    // Haptic for spin start
    func spinStart() {
        mediumImpact.impactOccurred()
    }

    // Haptic for individual reel stop
    func reelStop() {
        let lightImpact = UIImpactFeedbackGenerator(style: .light)
        lightImpact.impactOccurred()
    }

    // Haptic for regular win
    func win() {
        heavyImpact.impactOccurred()
    }

    // Haptic for big win (jackpot)
    func bigWin() {
        notification.notificationOccurred(.success)
    }
}
