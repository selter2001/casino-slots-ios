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

    // Haptic for regular win (legacy - use celebrateWin instead)
    func win() {
        heavyImpact.impactOccurred()
    }

    // Haptic for big win (legacy - use celebrateWin instead)
    func bigWin() {
        notification.notificationOccurred(.success)
    }

    // Tiered win celebration haptics
    func celebrateWin(tier: WinTier) {
        switch tier {
        case .small:
            let lightImpact = UIImpactFeedbackGenerator(style: .light)
            lightImpact.impactOccurred()
        case .big:
            let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
            mediumImpact.impactOccurred()
        case .mega:
            let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
            heavyImpact.impactOccurred()
        case .jackpot:
            // Double-burst pattern for maximum excitement
            let notification = UINotificationFeedbackGenerator()
            notification.notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                notification.notificationOccurred(.success)
            }
        }
    }

    // Subtle haptic for bet adjustment
    func betChange() {
        let softImpact = UIImpactFeedbackGenerator(style: .soft)
        softImpact.impactOccurred(intensity: 0.3)
    }

    // Distinctive haptic for scatter hit
    func scatterHit() {
        let notification = UINotificationFeedbackGenerator()
        notification.notificationOccurred(.warning)
    }
}
