import SwiftUI

struct WinCelebrationView: View {
    let tier: WinTier
    let isActive: Bool
    let onDismiss: () -> Void

    @State private var particles: [Particle] = []
    @State private var showTierText = false

    private struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var velocityX: CGFloat
        var velocityY: CGFloat
        var rotation: Double
        var color: Color
        var size: CGFloat
        var opacity: Double
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Particle system
                Canvas { context, size in
                    for particle in particles {
                        let center = CGPoint(x: particle.x, y: particle.y)
                        let circle = Circle().path(in: CGRect(
                            x: particle.x - particle.size / 2,
                            y: particle.y - particle.size / 2,
                            width: particle.size,
                            height: particle.size
                        ))

                        context.fill(
                            circle,
                            with: .color(particle.color.opacity(particle.opacity))
                        )
                    }
                }

                // Tier display text
                if showTierText {
                    VStack {
                        Text(tier.displayName)
                            .font(.system(size: 60, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Theme.gold, Theme.accent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Theme.gold.opacity(0.6), radius: 20)
                            .shadow(color: Theme.gold.opacity(0.3), radius: 40)
                            .scaleEffect(showTierText ? 1.0 : 0.3)
                            .opacity(showTierText ? 1.0 : 0.0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                animateParticles(duration: tier.celebrationDuration)

                // Animate tier text
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1)) {
                    showTierText = true
                }

                // Fade out tier text
                DispatchQueue.main.asyncAfter(deadline: .now() + tier.celebrationDuration * 0.5) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        showTierText = false
                    }
                }

                // For jackpot, add a second burst
                if tier == .jackpot {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        generateParticles(in: geometry.size, golden: true)
                    }
                }

                // Auto-dismiss
                DispatchQueue.main.asyncAfter(deadline: .now() + tier.celebrationDuration) {
                    onDismiss()
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func generateParticles(in size: CGSize, golden: Bool = false) {
        let colors: [Color] = golden
            ? [Theme.gold, Theme.gold, Theme.goldDark, .yellow]
            : [.red, .yellow, .green, .blue, .orange, .purple, .cyan]

        let count = golden ? tier.particleCount / 2 : tier.particleCount

        for _ in 0..<count {
            let particle = Particle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...(size.height * 0.2)),
                velocityX: CGFloat.random(in: -100...100),
                velocityY: CGFloat.random(in: -200...0),
                rotation: Double.random(in: 0...360),
                color: colors.randomElement() ?? .white,
                size: CGFloat.random(in: 4...12),
                opacity: 1.0
            )
            particles.append(particle)
        }
    }

    private func animateParticles(duration: TimeInterval) {
        let startTime = Date()

        Timer.scheduledTimer(withTimeInterval: 1/60.0, repeats: true) { timer in
            let elapsed = Date().timeIntervalSince(startTime)
            let dt = 1.0 / 60.0

            if elapsed >= duration {
                timer.invalidate()
                particles.removeAll()
                return
            }

            // Update particle physics
            for i in 0..<particles.count {
                particles[i].velocityY += 800 * dt  // Gravity
                particles[i].x += particles[i].velocityX * dt
                particles[i].y += particles[i].velocityY * dt
                particles[i].rotation += 180 * dt

                // Fade out in last 30% of duration
                let fadeStartTime = duration * 0.7
                if elapsed > fadeStartTime {
                    let fadeProgress = (elapsed - fadeStartTime) / (duration - fadeStartTime)
                    particles[i].opacity = max(0, 1.0 - fadeProgress)
                }
            }

            // Remove off-screen particles
            particles.removeAll { particle in
                particle.y > UIScreen.main.bounds.height + 50 || particle.opacity <= 0
            }
        }
    }
}
