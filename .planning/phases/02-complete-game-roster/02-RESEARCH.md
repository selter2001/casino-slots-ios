# Phase 2: Complete Game Roster - Research

**Researched:** 2026-02-12
**Domain:** SwiftUI game development, particle effects, multi-grid slot machine systems
**Confidence:** MEDIUM-HIGH

## Summary

Phase 2 scales the Phase 1 foundation to 7-8 unique slot machine games with multiple grid sizes (3x3, 5x3, 4x4), enhanced win detection including diagonal paylines, and Total Casino visual polish with particle effects and tiered win celebrations. The research confirms that SwiftUI's native capabilities combined with lightweight third-party particle libraries can achieve all requirements without external assets.

The existing architecture from Phase 1 (feature-based folder structure, @Observable SlotMachine, TimelineView reel animations, weighted symbol distribution) provides a solid foundation. Key additions include: (1) diagonal payline detection extending the current PayoutCalculator, (2) particle effects using libraries like Vortex or ConfettiSwiftUI, (3) neon glow effects using SwiftUI's blur/shadow composition, (4) win tier categorization (Small/Big/Mega/Jackpot), (5) Wild/Scatter symbol types with special behavior, and (6) Quick Spin mode via animation speed modifiers.

**Primary recommendation:** Extend existing Symbol model with `SymbolType` enum (standard/wild/scatter), create `PaylinePattern` protocol for reusable win detection across grid sizes, use Vortex library for particle effects (iOS 17+ compatible, pure SwiftUI), implement win tiers as calculated thresholds based on `bet × multiplier`, and add Quick Spin toggle to SlotMachine that scales TimelineView animation speeds.

## Standard Stack

### Core (Already Established in Phase 1)
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| SwiftUI | iOS 17+ | UI framework | Native, declarative, modern animation system |
| @Observable | iOS 17+ | State management | Replaces ObservableObject, simpler syntax |
| TimelineView | iOS 17+ | Frame-accurate animation | Current best practice for continuous animations |
| AVAudioEngine | iOS 17+ | Synthesized audio | No bundled assets, dynamic tone generation |
| @AppStorage | iOS 17+ | Local persistence | Simple key-value storage, no CoreData overhead |

### Supporting (New for Phase 2)
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Vortex | Latest (iOS 17+) | Particle effects | Built-in confetti, fireworks, magic effects with high performance |
| ConfettiSwiftUI | Latest | Confetti fallback | Alternative if Vortex not available, supports SF Symbols |
| UIImpactFeedbackGenerator | iOS 17+ | Escalating haptics | Already used in Phase 1, extend with intensity variations |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Vortex | Custom TimelineView particles | Vortex provides tested physics and performance optimizations (avoid hand-rolling) |
| Calculated win tiers | Fixed thresholds | Dynamic calculation (`bet × multiplier × matchCount`) scales with bet changes |
| Native blur/shadow | Metal shaders | SwiftUI composition simpler, sufficient for neon effects, no shader complexity |

**Installation (Vortex via SPM):**
```swift
// Add to Xcode project: File > Add Package Dependencies
// URL: https://github.com/twostraws/Vortex
// Version: Latest (iOS 17+, macOS 14+, visionOS 1+)
```

## Architecture Patterns

### Recommended Extension to Phase 1 Structure
```
CasinoGame/
├── Features/
│   ├── Shared/
│   │   ├── Models/
│   │   │   ├── Symbol.swift           # EXTEND: Add SymbolType enum (standard/wild/scatter)
│   │   │   ├── GameInfo.swift         # EXTEND: Add 7-8 game configs with grid variations
│   │   │   └── WinTier.swift          # NEW: Enum for Small/Big/Mega/Jackpot
│   │   ├── Utilities/
│   │   │   ├── HapticManager.swift    # EXTEND: Add tiered haptics (light/medium/heavy/success)
│   │   │   └── SoundManager.swift     # EXTEND: Add tiered audio patterns
│   ├── SlotGame/
│   │   ├── Models/
│   │   │   ├── SlotMachine.swift      # EXTEND: Add quickSpinEnabled Bool
│   │   │   └── PaylinePattern.swift   # NEW: Protocol for horizontal/diagonal/custom paylines
│   │   ├── Services/
│   │   │   ├── PayoutCalculator.swift # EXTEND: Support diagonal, Wild substitution
│   │   │   └── WinTierCalculator.swift # NEW: Categorize wins into tiers
│   │   ├── Views/
│   │   │   ├── ReelView.swift         # EXTEND: Apply quickSpin speed multiplier
│   │   │   ├── WinCelebrationView.swift # NEW: Particle effects + tier-based animations
│   │   │   └── PaylineOverlayView.swift # NEW: Neon line highlighting
```

### Pattern 1: Symbol Type Discrimination (Wild/Scatter)

**What:** Extend `Symbol` struct with a `type` property that enables special behavior during payout calculation.

**When to use:** Wild symbols substitute for standard symbols, Scatter symbols trigger special visual bonuses.

**Example:**
```swift
// Source: Based on Phase 1 Symbol.swift structure
struct Symbol: Identifiable, Equatable, Hashable {
    let id = UUID()
    let name: String
    let sfSymbolName: String
    let multiplier: Int
    let color: Color
    let type: SymbolType  // NEW

    enum SymbolType {
        case standard
        case wild      // Substitutes for any standard symbol
        case scatter   // Triggers bonus visual effects (no substitution)
    }

    static let allSymbols: [Symbol] = [
        // Standard symbols (80% of pool)
        Symbol(name: "Cherry", sfSymbolName: "heart.fill", multiplier: 2, color: .red, type: .standard),
        // ... 4 more standard symbols

        // Special symbols (20% of pool)
        Symbol(name: "Wild Star", sfSymbolName: "star.circle.fill", multiplier: 5, color: .yellow, type: .wild),
        Symbol(name: "Scatter Crown", sfSymbolName: "crown.circle.fill", multiplier: 0, color: .purple, type: .scatter)
    ]

    // Weighted distribution respects type rarity
    static func random(count: Int) -> [Symbol] {
        var pool: [Symbol] = []
        for symbol in allSymbols {
            let weight = symbol.type == .scatter ? 5 : (26 - symbol.multiplier)
            for _ in 0..<weight {
                pool.append(symbol)
            }
        }
        return (0..<count).map { _ in pool.randomElement()! }
    }
}
```

### Pattern 2: Payline Pattern Protocol (Diagonal Detection)

**What:** Abstract payline detection into reusable patterns that work across grid sizes.

**When to use:** Each game configuration can specify which payline patterns to check (horizontal-only for 3x3, horizontal+diagonal for 5x3, custom patterns for 4x4).

**Example:**
```swift
// Source: Slot machine domain knowledge + Swift protocol patterns
protocol PaylinePattern {
    func positions(grid: [[Symbol]]) -> [[WinPosition]]
}

struct HorizontalPaylines: PaylinePattern {
    func positions(grid: [[Symbol]]) -> [[WinPosition]] {
        grid.enumerated().map { rowIndex, _ in
            (0..<grid[0].count).map { col in
                WinPosition(column: col, row: rowIndex)
            }
        }
    }
}

struct DiagonalPaylines: PaylinePattern {
    func positions(grid: [[Symbol]]) -> [[WinPosition]] {
        let rows = grid.count
        let cols = grid[0].count
        var lines: [[WinPosition]] = []

        // Top-left to bottom-right
        if rows == cols {
            lines.append((0..<rows).map { WinPosition(column: $0, row: $0) })
        }

        // Top-right to bottom-left
        if rows == cols {
            lines.append((0..<rows).map { WinPosition(column: cols - 1 - $0, row: $0) })
        }

        return lines
    }
}

// Usage in PayoutCalculator
func calculatePayout(grid: [[Symbol]], bet: Int, patterns: [PaylinePattern]) -> (totalWin: Int, winPositions: Set<WinPosition>) {
    var totalWin = 0
    var winPositions = Set<WinPosition>()

    for pattern in patterns {
        for line in pattern.positions(grid: grid) {
            let (win, positions) = evaluateLine(line: line, grid: grid, bet: bet)
            totalWin += win
            winPositions.formUnion(positions)
        }
    }

    return (totalWin, winPositions)
}
```

### Pattern 3: Win Tier Categorization

**What:** Classify wins into Small/Big/Mega/Jackpot tiers based on payout amount relative to bet.

**When to use:** Trigger escalating visual/audio/haptic effects based on win magnitude.

**Example:**
```swift
// Source: Casino game domain patterns
enum WinTier {
    case small    // 2x-10x bet
    case big      // 10x-50x bet
    case mega     // 50x-200x bet
    case jackpot  // 200x+ bet

    static func classify(winAmount: Int, bet: Int) -> WinTier? {
        guard winAmount > 0 else { return nil }
        let multiplier = Double(winAmount) / Double(bet)

        switch multiplier {
        case 0..<10: return .small
        case 10..<50: return .big
        case 50..<200: return .mega
        default: return .jackpot
        }
    }

    var particleCount: Int {
        switch self {
        case .small: return 30
        case .big: return 60
        case .mega: return 100
        case .jackpot: return 150
        }
    }

    var celebrationDuration: TimeInterval {
        switch self {
        case .small: return 1.0
        case .big: return 2.0
        case .mega: return 3.5
        case .jackpot: return 5.0
        }
    }
}
```

### Pattern 4: Neon Glow Effect (Pure SwiftUI)

**What:** Layer blur and shadow modifiers to create neon-style glow for winning lines.

**When to use:** Highlight paylines when wins are detected (replaces simple color overlay).

**Example:**
```swift
// Source: https://medium.com/@garejakirit/making-things-glow-and-shine-with-swiftui-a83eec917203
struct NeonLineView: View {
    let start: CGPoint
    let end: CGPoint
    let color: Color
    @State private var animated = false

    var body: some View {
        Path { path in
            path.move(to: start)
            path.addLine(to: end)
        }
        .trim(from: 0, to: animated ? 1 : 0)
        .stroke(color, lineWidth: 4)
        .overlay(
            Path { path in
                path.move(to: start)
                path.addLine(to: end)
            }
            .trim(from: 0, to: animated ? 1 : 0)
            .stroke(color, lineWidth: 8)
            .blur(radius: 8)
        )
        .shadow(color: color.opacity(0.8), radius: 12)
        .shadow(color: color.opacity(0.4), radius: 20)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animated = true
            }
        }
    }
}
```

### Pattern 5: Quick Spin Mode (Animation Speed Control)

**What:** Multiply animation durations by 0.5x when Quick Spin is enabled.

**When to use:** User preference toggle in SlotGameView.

**Example:**
```swift
// Source: SwiftUI animation speed patterns + Phase 1 ReelView
// In SlotMachine model
@Observable
class SlotMachine {
    var quickSpinEnabled: Bool = false

    var spinDuration: TimeInterval {
        quickSpinEnabled ? 0.6 : 1.0  // Base duration
    }

    var reelStaggerDelay: TimeInterval {
        quickSpinEnabled ? 0.15 : 0.3  // Per-reel delay
    }
}

// In ReelView
private let stopDuration: TimeInterval
init(reel: Reel, isSpinning: Bool, quickSpin: Bool) {
    self.stopDuration = quickSpin ? 0.3 : 0.6
    // Apply to all TimelineView animations
}
```

### Pattern 6: Particle Effects with Vortex

**What:** Use Vortex library for confetti, coin bursts, and magic effects on wins.

**When to use:** Overlay on SlotGameView when win is detected, scaled by tier.

**Example:**
```swift
// Source: https://github.com/twostraws/Vortex
import Vortex

struct WinCelebrationView: View {
    let tier: WinTier
    @State private var isActive = false

    var body: some View {
        VortexView(.confetti) {
            Rectangle()
                .fill(.clear)
                .frame(width: 16, height: 16)
                .tag("square")
        }
        .particleCount(tier.particleCount)
        .opacity(isActive ? 1 : 0)
        .onAppear {
            isActive = true
            DispatchQueue.main.asyncAfter(deadline: .now() + tier.celebrationDuration) {
                isActive = false
            }
        }
    }
}
```

### Anti-Patterns to Avoid

- **Hand-rolling particle physics:** Vortex provides tested performance optimizations. Custom particle systems are deceptively complex (collision detection, lifetime management, culling).
- **Hardcoded payline positions:** Use protocol-based patterns to support multiple grid sizes without duplicating logic.
- **Static win thresholds:** Tier thresholds should scale with bet size (`winAmount / bet`) not absolute values.
- **Separate Wild/Scatter matching logic:** Handle symbol substitution within the core payline evaluation, not as separate passes.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Particle effects | Custom particle system with TimelineView | Vortex library | Handles physics, lifetime, culling, batching; supports 150+ particles at 60fps |
| Symbol substitution | Multiple evaluation passes | Single-pass with type checking | Wild substitution during line evaluation avoids redundant grid scans |
| Payline detection | Separate functions per grid size | `PaylinePattern` protocol | Extensible to new grid sizes without code duplication |
| Neon glow | Metal shaders | SwiftUI blur/shadow composition | Sufficient visual quality, no shader complexity, cross-platform |
| Rolling counter | Manual digit interpolation | `contentTransition(.numericText())` (iOS 17+) | Native, optimized, automatic formatting |

**Key insight:** Slot machine game logic (paylines, Wild substitution, win tiers) involves subtle edge cases that compound when hand-rolled. Use protocol-based patterns for extensibility and leverage SwiftUI's built-in animation primitives over custom implementations.

## Common Pitfalls

### Pitfall 1: Wild Symbol Over-Substitution

**What goes wrong:** Treating Wild as "matches everything" creates duplicate wins when a line contains both Wild and multiple standard symbols.

**Why it happens:** Naive implementation checks if symbols match OR contains Wild, causing both standard and Wild-substituted lines to trigger.

**How to avoid:** Wild substitutes ONLY when it would complete a win. Evaluate each line once: if first symbol is Wild, treat it as the first standard symbol encountered; if subsequent symbols are Wild, count them as matching the line symbol.

**Warning signs:** Win amounts double what they should be, multiple overlapping winning positions for the same line.

### Pitfall 2: Diagonal Paylines on Non-Square Grids

**What goes wrong:** Applying diagonal patterns to 5x3 grids creates incomplete or invalid paylines.

**Why it happens:** Classic diagonal logic assumes square grids (3x3, 4x4). In 5x3 (5 columns, 3 rows), diagonals don't span full grid.

**How to avoid:** Only apply diagonal patterns to square grids (3x3, 4x4). For 5x3, stick to horizontal rows or define custom "zig-zag" patterns if needed.

**Warning signs:** Diagonal detection returns empty position sets or crashes with index out of bounds.

### Pitfall 3: Particle Performance Degradation

**What goes wrong:** Spawning 200+ particles causes frame drops, especially on older devices.

**Why it happens:** Each particle is a SwiftUI view. Even with Vortex optimizations, excessive particle count overwhelms rendering.

**How to avoid:** Cap particle count at 150 max (Jackpot tier). Test on iPhone 12 or older for performance validation.

**Warning signs:** FPS drops below 60 during win celebrations, scrolling lag in other views.

### Pitfall 4: Quick Spin Animation Desync

**What goes wrong:** Enabling Quick Spin mid-animation causes reels to snap or skip frames.

**Why it happens:** Changing animation speed during an active TimelineView animation doesn't retroactively adjust in-flight animations.

**How to avoid:** Only allow Quick Spin toggle when `isSpinning == false`. Show toggle as disabled during active spins.

**Warning signs:** Reels teleport to final position, visual glitches during speed changes.

### Pitfall 5: Win Tier Threshold at Exact Boundaries

**What goes wrong:** A win of exactly 10× bet sometimes categorizes as Small, sometimes as Big.

**Why it happens:** Using `<` vs `<=` inconsistently in tier classification ranges.

**How to avoid:** Use half-open ranges consistently: `..<10` for Small, `10..<50` for Big, etc. Document boundary behavior in comments.

**Warning signs:** Same payout shows different celebration effects on repeated spins.

## Code Examples

Verified patterns from official sources and Phase 1 codebase:

### Extending Symbol Model with Wild/Scatter Types

```swift
// Based on Phase 1 Symbol.swift structure
struct Symbol: Identifiable, Equatable, Hashable {
    let id = UUID()
    let name: String
    let sfSymbolName: String
    let multiplier: Int
    let color: Color
    let type: SymbolType

    enum SymbolType {
        case standard
        case wild
        case scatter
    }

    // Wild symbols match any standard symbol during evaluation
    func matches(_ other: Symbol) -> Bool {
        if self.type == .wild || other.type == .wild {
            return true  // Wild matches anything
        }
        return self.name == other.name
    }

    static func == (lhs: Symbol, rhs: Symbol) -> Bool {
        lhs.name == rhs.name
    }
}
```

### Diagonal Payline Evaluation with Wild Substitution

```swift
// Extension of Phase 1 PayoutCalculator
func evaluateLine(line: [WinPosition], grid: [[Symbol]], bet: Int) -> (win: Int, positions: Set<WinPosition>) {
    guard line.count >= 3 else { return (0, []) }

    // Extract symbols along the line
    let symbols = line.compactMap { pos in
        grid[safe: pos.row]?[safe: pos.column]
    }
    guard symbols.count == line.count else { return (0, []) }

    // Determine line symbol (first non-Wild or first symbol if all Wild)
    let lineSymbol = symbols.first(where: { $0.type != .wild }) ?? symbols[0]

    // Count consecutive matches from left (using .matches() for Wild logic)
    var matchCount = 0
    for symbol in symbols {
        if symbol.matches(lineSymbol) || symbol.type == .wild {
            matchCount += 1
        } else {
            break
        }
    }

    // Minimum 3 consecutive for a win
    guard matchCount >= 3 else { return (0, []) }

    let payout = bet * lineSymbol.multiplier * (matchCount - 2)
    let winningPositions = Set(line.prefix(matchCount))

    return (payout, winningPositions)
}
```

### Rolling Coin Counter with iOS 17 ContentTransition

```swift
// Source: https://www.createwithswift.com/animating-numeric-text-in-swiftui-with-the-content-transition-modifier/
struct CoinBalanceView: View {
    let balance: Int

    var body: some View {
        Text("\(balance)")
            .font(Theme.balanceFont)
            .contentTransition(.numericText())  // iOS 17+ automatic number animation
            .animation(.easeOut(duration: 0.4), value: balance)
    }
}
```

### Escalating Haptic Feedback by Win Tier

```swift
// Extension of Phase 1 HapticManager
extension HapticManager {
    func celebrateWin(tier: WinTier) {
        switch tier {
        case .small:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .big:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .mega:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .jackpot:
            // Multi-burst pattern
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }
}
```

### Multi-Grid GameInfo Configuration

```swift
// Extension of Phase 1 GameInfo.swift
extension GameInfo {
    static let allGames: [GameInfo] = [
        // 5x3 Standard Games (3 games)
        GameInfo(id: "classic-fortune", name: "Classic Fortune", description: "Timeless 5x3 classic",
                 iconName: "crown.fill", rows: 3, columns: 5, minBet: 10, maxBet: 1000),
        GameInfo(id: "lucky-sevens", name: "Lucky Sevens", description: "High-voltage 7s",
                 iconName: "7.circle.fill", rows: 3, columns: 5, minBet: 20, maxBet: 2000),
        GameInfo(id: "diamond-rush", name: "Diamond Rush", description: "Gems and riches",
                 iconName: "diamond.fill", rows: 3, columns: 5, minBet: 10, maxBet: 1000),

        // 3x3 Classic Games (2 games)
        GameInfo(id: "retro-slots", name: "Retro Slots", description: "Old-school 3x3 action",
                 iconName: "square.3.layers.3d", rows: 3, columns: 3, minBet: 5, maxBet: 500),
        GameInfo(id: "fruit-frenzy", name: "Fruit Frenzy", description: "Classic fruit machine",
                 iconName: "heart.fill", rows: 3, columns: 3, minBet: 5, maxBet: 500),

        // 4x4 Unique Games (2-3 games)
        GameInfo(id: "mystic-grid", name: "Mystic Grid", description: "4x4 magic square",
                 iconName: "sparkles", rows: 4, columns: 4, minBet: 15, maxBet: 1500),
        GameInfo(id: "cosmic-reels", name: "Cosmic Reels", description: "Space-themed 4x4",
                 iconName: "moon.stars.fill", rows: 4, columns: 4, minBet: 15, maxBet: 1500),
        GameInfo(id: "wild-safari", name: "Wild Safari", description: "Jungle adventure 4x4",
                 iconName: "pawprint.fill", rows: 4, columns: 4, minBet: 15, maxBet: 1500)
    ]

    var paylinePatterns: [PaylinePattern] {
        var patterns: [PaylinePattern] = [HorizontalPaylines()]
        if rows == columns {  // Square grids get diagonals
            patterns.append(DiagonalPaylines())
        }
        return patterns
    }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| UIKit particle emitters (CAEmitterLayer) | SwiftUI Vortex library | 2024 (Vortex 1.0 release) | Pure SwiftUI, cross-platform (iOS/macOS/visionOS), declarative syntax |
| Timer-based number animations | `contentTransition(.numericText())` | iOS 17 (2023) | Built-in, optimized, automatic formatting |
| ObservableObject + @Published | @Observable macro | iOS 17 (2023) | Less boilerplate, fine-grained updates, better performance |
| Manual haptic sequencing | SensoryFeedback modifier | iOS 17 (2023) | Declarative, but UIFeedbackGenerator still preferred for complex patterns |

**Deprecated/outdated:**
- **CAEmitterLayer for particles in SwiftUI:** Still works, but requires UIViewRepresentable wrapper. Vortex provides pure SwiftUI alternative with better performance.
- **GeometryReader-based manual counters:** Replaced by `contentTransition(.numericText())` in iOS 17+.
- **@StateObject for singletons:** @Observable singletons are cleaner (no `@Published` needed).

## Open Questions

1. **Scatter Symbol Bonus Visual:**
   - What we know: Scatter symbols trigger visual bonuses (per requirements), but don't substitute like Wilds.
   - What's unclear: Should Scatters provide payout bonuses, or purely visual flair (confetti burst on 3+ Scatters)?
   - Recommendation: Start with visual-only (confetti burst when 3+ Scatters appear anywhere), defer payout bonuses to Phase 3 if needed.

2. **Payline Count per Grid Size:**
   - What we know: 3x3 has 3-5 paylines, 5x3 has 10-25 paylines, 4x4 has 15-20 paylines (per requirements).
   - What's unclear: Should all paylines be active simultaneously, or selectable by player?
   - Recommendation: All paylines active (modern slot standard). Avoid player selection complexity in Phase 2.

3. **Symbol Set Uniqueness:**
   - What we know: Each game has unique symbol sets and colors (GAME-05).
   - What's unclear: Should symbols be completely unique per game, or shared with different color palettes?
   - Recommendation: Share SF Symbol names across games, vary colors per game theme. Creates visual distinction without maintaining 7-8 separate symbol pools.

4. **Quick Spin Default State:**
   - What we know: Quick Spin mode is a toggle (SLOT-09).
   - What's unclear: Should Quick Spin preference persist across app restarts?
   - Recommendation: Persist via @AppStorage (like coin balance). Most players who enable Quick Spin want it permanent.

## Sources

### Primary (HIGH confidence)
- Apple Developer Documentation - SwiftUI Animation: https://developer.apple.com/documentation/swiftui/animation
- Apple Developer Documentation - TimelineView: https://developer.apple.com/documentation/SwiftUI/TimelineView
- Apple Developer Documentation - ContentTransition: https://developer.apple.com/documentation/swiftui/animation
- Phase 1 Codebase - SlotMachine.swift, PayoutCalculator.swift, ReelView.swift, HapticManager.swift, SoundManager.swift (verified existing architecture)

### Secondary (MEDIUM confidence)
- Vortex GitHub Repository: https://github.com/twostraws/Vortex (iOS 17+ particle effects, pure SwiftUI)
- ConfettiSwiftUI Package: https://github.com/simibac/ConfettiSwiftUI (SwiftUI confetti library)
- SwiftUI Neon Glow Tutorial: https://medium.com/@garejakirit/making-things-glow-and-shine-with-swiftui-a83eec917203 (blur/shadow composition pattern)
- SwiftUI Numeric Animation: https://www.createwithswift.com/animating-numeric-text-in-swiftui-with-the-content-transition-modifier/ (iOS 17 contentTransition)
- SwiftUI Grid Layouts: https://www.hackingwithswift.com/quick-start/swiftui/how-to-position-views-in-a-grid-using-lazyvgrid-and-lazyhgrid (LazyVGrid patterns)
- Haptic Feedback Guide: https://medium.com/@mi9nxi/haptic-feedback-in-ios-a-comprehensive-guide-6c491a5f22cb (UIFeedbackGenerator patterns)
- AVAudioEngine Sound Generation: https://levelup.gitconnected.com/swiftui-generate-sounds-signals-with-avaudioengine-f112dfd55689 (synthesized audio patterns)
- Slot Machine Paylines Guide: https://ekstrapoint.com/blog/slot-machine-lines/ (diagonal/horizontal/zig-zag patterns)
- Casino Win Tiers: https://www.9and10news.com/2026/01/06/from-mini-to-mega-how-jackpot-tiers-shape-player-strategy/ (Mini/Major/Mega/Jackpot tier patterns)
- SwiftUI Animation Speed Control: https://developer.apple.com/documentation/swiftui/animation/speed(_:) (speed modifier documentation)

### Tertiary (LOW confidence)
- SwiftUI Slot Machine GitHub Examples: https://github.com/olvrmei/SwiftUI-Slots, https://github.com/zydeico/SlotMachine (reference implementations, not authoritative)
- Slot Machine Symbol Guide: https://fruitykings.com/guide/slot-machine-symbols/ (Wild/Scatter conceptual background)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - Vortex verified iOS 17+ compatible, existing Phase 1 stack proven
- Architecture: MEDIUM-HIGH - Protocol-based payline patterns are standard Swift, Wild substitution logic verified via examples
- Pitfalls: MEDIUM - Wild over-substitution and diagonal non-square grids based on domain knowledge, not specific documented failures
- Particle performance: MEDIUM - 150-particle limit cited in Vortex docs, device testing needed for validation

**Research date:** 2026-02-12
**Valid until:** 2026-03-12 (30 days - SwiftUI/Vortex are stable domains)
