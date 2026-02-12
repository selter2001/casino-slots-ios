# Project Research Summary

**Project:** iOS Social Casino Slot Machine App
**Domain:** Social casino / slot machine simulator (SwiftUI)
**Researched:** 2026-02-12
**Confidence:** HIGH

## Executive Summary

This project is a social casino slot machine simulator for iOS 17+ built entirely in SwiftUI with zero external dependencies and SF Symbols as the sole visual asset system. Research shows experts build these apps using protocol-oriented game configuration systems (7-8 game variants as data, not code), explicit state machines to coordinate async spin cycles, and native iOS 17 APIs that eliminate dependency needs (Metal shaders for particles, `.sensoryFeedback()` for haptics, `KeyframeAnimator` for reel spins, `.contentTransition(.numericText())` for coin counters). The recommended approach is MVVM with `@Observable` ViewModels, reusable SwiftUI components for grids adaptable to 3x3/5x3/4x4 layouts, and centralized `@AppStorage` for persistence.

The critical technical risk is animation performance degradation from implicit animations across multiple simultaneous games—this pitfall is cumulative and cannot be easily fixed retroactively. Prevention requires establishing explicit animation patterns (`withAnimation()` with value triggers, iOS 17's `.animation(_:body:)` for scoped animations) from the very first prototype. Secondary risks include type checker timeouts from complex view hierarchies (mitigated by aggressive view decomposition), RNG predictability breaking game fairness (requires statistical testing with 100K+ spins), and App Store rejection under Guideline 5.3 (requires explicit disclaimers that no real money is involved).

The roadmap should prioritize architectural foundations before feature breadth: Phase 1 establishes core loop patterns (single game with validated RNG, explicit animations, view decomposition), Phase 2 scales to multi-game architecture with protocol-based configs and memory profiling, Phase 3 adds grid variations and polish, Phase 4 completes the game roster. This ordering prevents architectural rework and ensures the "zero errors, lag-free on first build" requirement is achievable.

## Key Findings

### Recommended Stack

iOS 17+ provides all required capabilities natively, eliminating dependency needs entirely. SwiftUI with the `@Observable` macro (iOS 17+) replaces the old `ObservableObject` pattern with less boilerplate and better performance. Metal shaders integrated via `.visualEffect()`, `.layerEffect()`, and `.distortionEffect()` modifiers handle particle effects at 60fps minimum with hardware acceleration. `KeyframeAnimator` provides per-segment timing control for complex reel spin animations. `.sensoryFeedback()` replaces UIKit haptic APIs with native SwiftUI. `@AppStorage` suffices for preferences and non-critical state, though balance persistence requires proper file-based or CoreData storage to avoid data loss on app termination.

**Core technologies:**
- **SwiftUI iOS 17+**: Native UI framework — includes all needed APIs (animation, haptics, storage) without UIKit bridging
- **Metal Shaders**: Hardware-accelerated effects — particle systems (coin bursts, confetti) run 60fps via built-in modifiers, zero dependencies
- **`@Observable` + MVVM**: State management — cleaner than `ObservableObject`, better performance (observes only used properties)
- **`KeyframeAnimator`**: Complex animations — reel spinning with per-segment timing (linear → cubic → spring keyframes)
- **`.sensoryFeedback()`**: Haptic feedback — predefined styles (`.success`, `.warning`, `.impact`) replace UIKit generator APIs
- **SF Symbols 6**: All game icons — 6000+ symbols, no external assets, `.symbolEffect()` for animations
- **`@AppStorage`**: Settings persistence — preferences only; balance needs proper persistence (CoreData/files) to avoid async write data loss

**Alternatives rejected:**
- **Vortex/Pow libraries for particles**: External dependencies forbidden per spec; native Metal shaders + `TimelineView`+`Canvas` sufficient
- **CoreHaptics**: Overkill for slot game; predefined `.sensoryFeedback()` styles cover all needs
- **UIKit haptics/MVVM patterns**: SwiftUI-native approaches eliminate bridging complexity

### Expected Features

Social casino apps have strict feature expectations shaped by industry giants (2,500+ game catalogs in major apps). Users expect multiple slot machines (minimum 5-7 games), responsive spin mechanics with staggered reel stops for anticipation, clear payline systems (5 lines for 3x3, 10-25 for 5x3), visual win celebrations scaled to win size (small glow → big win window → jackpot particle fountain), persistent coin economy with daily bonuses to prevent depletion, and always-visible balance with animated counters. Sound and haptic feedback synced to visual events are table stakes for "juice."

**Must have (table stakes):**
- **Multiple slot machines** (7-8 games) — industry minimum is 5-7 distinct games with unique themes
- **Spin mechanism with animations** — tap to spin, staggered reel stops for tension, blur/scale during spin
- **Payline system** — visual line overlays, clear win highlighting (3x3 = 5 lines, 5x3 = 10-25 lines)
- **Win detection and payout** — immediate calculation, balance update, celebration scaled to win size
- **Coin economy with persistence** — virtual currency, daily bonus system, @AppStorage (or better) for balance
- **Visual/audio/haptic feedback** — symbol glow on wins, sound effects, haptics synced to events
- **Animated coin counter** — number roll-up on wins using `.contentTransition(.numericText())`
- **Game lobby** — grid navigation to select from available games

**Should have (competitive):**
- **SF Symbols aesthetic** — unique visual identity; constraint becomes feature (clean, iOS-native look)
- **Multiple grid sizes** — 3x3 (classic), 5x3 (standard), 4x4 (unique) for gameplay variety
- **Particle effects for wins** — confetti, coin showers, gold bursts scaled to win tier (Metal shaders)
- **Win tier celebrations** — distinct "Big Win," "Mega Win," "Jackpot" windows with escalating animations
- **Total Casino aesthetic** — Deep Navy + Gold/Orange gradients + neon accents (differentiates from garish competitors)
- **Streak bonuses** — 2x/3x/5x daily bonus multipliers for 3/7/14 consecutive logins
- **Quick spin mode** — accessibility option for faster animations

**Defer (v2+):**
- **Bonus round variations** — unique mechanics per game (free spins, multipliers, pick-em games) are high complexity
- **Game-specific achievements** — meta-progression layer not essential for core loop
- **Progressive unlocks** — games unlock as player levels (retention hook but adds complexity)
- **VIP/leveling systems** — not justified for 7-8 game scope
- **Tournaments/leaderboards** — require backend infrastructure

**Anti-features (do not build):**
- **Real money purchases** — predatory, regulatory complexity, violates social casino intent
- **Loot boxes/gacha mechanics** — manipulative dark pattern, regulatory scrutiny
- **Energy/stamina systems** — anti-pattern for slot games; players expect unlimited spins
- **Multiple currencies** — confuses players; single coin type only
- **Fake near-misses** — manipulative; use genuine RNG only
- **Misleading win displays** — only celebrate net-positive outcomes (win > bet)

### Architecture Approach

The recommended architecture is MVVM + protocol-oriented design with iOS 17's `@Observable` for state management. Define game variants (7-8 slots) via protocol conformance (`GameConfiguration` protocol with properties for grid size, symbols, paylines, RTP) rather than subclassing—each game becomes a struct conforming to the protocol, making game variants data instead of code. Use a centralized `GameRegistry` to manage all configs. Implement an enum-based finite state machine (`GameState`: idle → spinning → evaluating → celebrating/idle) to coordinate the async spin lifecycle and prevent invalid transitions (e.g., can't spin while spinning). Build reusable SwiftUI components (`ReelGridView`, `ReelSymbolView`) that adapt to different grid sizes via configuration, avoiding per-game view duplication. Separate concerns into layers: Models (data structures), GameEngine (protocol definitions, configs, RNG/payline logic), Features (Lobby, Game with ViewModels), Animations (coordinators and modifiers).

**Major components:**
1. **GameEngine (Protocol Layer)** — `GameConfiguration` protocol defines game rules (grid, symbols, paylines, RTP); `SpinEngine` (stateless RNG + win calculation); `PaylineEngine` (calculates wins across configurable payline patterns)
2. **Game State Management** — `GameViewModel` (@Observable) coordinates spin lifecycle via `GameState` finite state machine (idle → spinning → evaluating → celebrating → idle); holds current bet, balance, reel grid; triggers async operations on background, updates UI on @MainActor
3. **Reusable View Components** — `ReelGridView` (LazyVGrid adapts to 3x3/5x3/4x4), `ReelSymbolView` (single symbol with spin blur/scale), `GameControlsView` (bet adjustment, spin button), `WinAnimationView` (payline overlays, particle effects)
4. **Persistence Layer** — `AppStorageManager` (@Observable wrapper) centralizes all `@AppStorage` for preferences; critical balance data requires proper file-based or CoreData persistence (not @AppStorage due to async write risk)
5. **Lobby Navigation** — `AppCoordinator` (@Observable) holds navigation state; `LobbyViewModel` exposes game list from `GameRegistry`; `GameCard` reusable component displays game preview

**Critical patterns:**
- **Protocol-oriented game configs** — add new games without modifying engine code; configuration is data
- **State machine for lifecycle** — prevents invalid transitions (can't bet during spin); clear sequencing
- **Explicit animations only** — use `withAnimation()` or `.animation(_:value:)` to prevent implicit animation explosion
- **@Observable over ObservableObject** — less boilerplate, better performance (iOS 17+)
- **Centralized persistence** — single `AppStorageManager` instead of scattered @AppStorage properties

**Anti-patterns to avoid:**
- **Hardcoded game logic in views** — keep views dumb; all logic in ViewModel or Engine
- **ObservableObject + @Published** — outdated for iOS 17+; use `@Observable`
- **Monolithic per-game views** — avoid `Classic777View`, `FruitBurstView` duplication; single `GameContainerView` accepts config
- **Implicit .animation() modifiers** — causes performance degradation; use explicit value-based animations
- **GeometryReader in primary layout** — breaks layouts (top-left clustering); use in background/overlay for measurement only

### Critical Pitfalls

Research identified 13 pitfalls across critical (5), moderate (5), and minor (3) severity. The most dangerous is animation performance degradation from implicit animations—with 7-8 games each having 9-25 symbol positions, any unrelated state update can trigger hundreds of simultaneous animation recalculations if implicit `.animation()` is used. This is cumulative and nearly impossible to fix after the fact. Second is type checker timeouts from complex view hierarchies (compilation can fail or take 76.4%+ longer with nested conditionals and inline calculations). Third is @AppStorage limitations for critical data—UserDefaults persistence is asynchronous and non-atomic, causing balance loss on app termination or corruption from concurrent writes. Fourth is SF Symbols rendering failures in certain contexts (combining effects or using insufficient symbol layers breaks rendering with no error messages). Fifth is predictable RNG patterns from improper seeding or weighted randomness implementation errors, creating exploitable games or unfair RTPs.

1. **Implicit animation explosion** — Avoid `.animation()` without value parameter; use explicit `withAnimation()` and iOS 17's `.animation(_:body:)` for scoped animations; validate no animation bleed between games
2. **Type checker timeout in complex views** — Aggressively decompose views into `SlotReel`, `SymbolView`, `WinIndicator` components; add explicit type annotations; monitor build times <5s per file
3. **@AppStorage data loss** — Use @AppStorage ONLY for preferences (theme, sound settings); persist critical balance/state with CoreData or synchronous file writes; implement state validation on load
4. **SF Symbols not rendering** — Create symbol test harness early; validate all symbols + effects render at target grid sizes; test effect stacking; have fallback rendering; limit complex effects on 25+ simultaneous symbols
5. **Predictable RNG patterns** — Use `SystemRandomNumberGenerator` for production; implement weighted randomness correctly (cumulative probability ranges); run statistical tests (100K+ spins) to validate distribution matches expected RTP

**Moderate pitfalls:**
- **Memory leaks from @StateObject/@ObservedObject misuse** — use @StateObject for ownership, @ObservedObject only for passed-in objects; weak self in closures; profile with Instruments
- **GeometryReader breaking layouts** — avoid in primary hierarchy; use in overlay/background for measurement; center content explicitly
- **matchedGeometryEffect memory leaks** — avoid combining with onTapGesture; apply to background not container; correct modifier order
- **Particle effect performance degradation** — limit simultaneous emitters to 2-3; reuse instances; scale by device capability
- **Haptic feedback battery drain** — prepare generators in advance; use sparingly (significant events only); allow user disable

## Implications for Roadmap

Based on combined research findings, the roadmap must prioritize architectural foundations before scaling to feature breadth. The critical constraint is "zero errors, lag-free on first build"—this eliminates the option of iterative performance fixes and demands upfront pattern validation. The research reveals three architectural decisions that, if wrong initially, become nearly impossible to fix: animation patterns (implicit → explicit requires rewriting all animated views), view decomposition (complex views hit type checker limits), and state management (memory leaks compound with each game added). Therefore, Phase 1 must establish and validate these patterns with a single game prototype before expanding to the full 7-8 game roster.

### Suggested Phase Structure (6 Phases)

### Phase 1: Core Loop Foundation (Single Game Prototype)
**Rationale:** Establish all critical architectural patterns with minimal complexity (single 3x3 game) before scaling. This phase validates animation performance, view decomposition patterns, RNG statistical fairness, and state machine coordination. Failing to validate these patterns here makes them exponentially harder to fix in later phases.

**Delivers:**
- Single playable slot machine (3x3 grid, simplest variant)
- Validated RNG system with statistical testing (100K+ spins, RTP within 2% of design)
- Explicit animation patterns (withAnimation, no implicit modifiers)
- State machine for spin lifecycle (idle → spinning → evaluating → celebrating → idle)
- View decomposition pattern (ReelGridView, ReelSymbolView with <5s compile times)
- Persistence foundation (AppStorageManager for preferences, proper storage for balance)

**Addresses features:**
- Spin mechanism with animations (staggered reel stops, blur/scale effects)
- Payline system (5 lines for 3x3)
- Win detection and payout
- Visual/audio/haptic feedback (synced to spin events)
- Coin balance with animated counter (`.contentTransition(.numericText())`)

**Avoids pitfalls:**
- Implicit animation explosion (establish explicit withAnimation pattern)
- Type checker timeout (decompose views, monitor build times)
- Predictable RNG (implement SystemRandomNumberGenerator, statistical tests)
- @AppStorage data loss (proper persistence for balance from start)

**Research flag:** SKIP — core SwiftUI patterns are well-documented; RNG implementation needs validation testing but not additional research

---

### Phase 2: Protocol-Oriented Multi-Game Architecture
**Rationale:** With patterns validated, scale architecture to support 7-8 game variants using protocol-oriented design. This phase transforms the single game into a configurable system where games are data (protocol conformance) not code duplication. Memory management patterns are critical here—7-8 ViewModels in memory simultaneously can create leaks if state ownership is unclear.

**Delivers:**
- `GameConfiguration` protocol system (grid size, symbols, paylines, RTP properties)
- `GameRegistry` with 3 distinct game configs (Classic777 3x3, FruitBurst 5x3, DiamondLuxe 4x4)
- Reusable `GameContainerView` that adapts to any GameConfiguration
- `AppCoordinator` for navigation state
- `LobbyView` with game selection grid (GameCard components)
- Memory profiling with Instruments (validate no leaks across game switches)

**Uses stack elements:**
- `@Observable` for ViewModels and coordinator
- LazyVGrid for game selection lobby
- matchedGeometryEffect for lobby → game transitions (if performance allows)

**Implements architecture:**
- Protocol-oriented GameEngine layer
- Lobby Navigation layer (AppCoordinator + LobbyViewModel)
- Centralized AppStorageManager

**Avoids pitfalls:**
- Memory leaks from StateObject/ObservedObject misuse (establish ownership patterns)
- Animation bleed between games (validate scoped animations work correctly)
- Monolithic per-game views (single GameContainerView for all configs)

**Research flag:** SKIP — protocol-oriented patterns well-documented in Swift.org docs; lobby UX is standard

---

### Phase 3: Grid Variations and Polish Layer
**Rationale:** With multi-game architecture proven, add gameplay variety through grid size variations and visual polish. This phase validates that RTP/payline calculations work correctly across different grid geometries and that the Total Casino aesthetic is cohesive. Particle effects are added here after core performance is validated—they're the first feature to cut if performance budgets are tight.

**Delivers:**
- Full grid size support (3x3, 5x3, 4x4 grids)
- Payline pattern library (5 lines for 3x3, 10-25 for 5x3, 15-20 for 4x4)
- RTP validation for each grid size (statistical testing per variant)
- Total Casino aesthetic implementation (Deep Navy + Gold/Orange gradients, neon accents)
- Metal shader particle effects (coin bursts, confetti, sparkles)
- Win tier celebration system ("Big Win," "Mega Win," "Jackpot" windows)
- Quick spin mode (accessibility toggle for faster animations)

**Addresses features:**
- Multiple grid sizes (differentiator)
- Particle effects for wins (differentiator)
- Win tier celebrations (competitive feature)
- Total Casino aesthetic refinement (brand differentiation)
- Quick spin mode (accessibility)

**Avoids pitfalls:**
- GeometryReader breaking layouts (use overlay/background for measurement only)
- Particle effect performance degradation (limit to 2-3 simultaneous emitters, scale by device)
- RTP misconceptions (validate RTP statistically for each grid size, document payout tables)

**Research flag:** NEEDS RESEARCH — Metal shader implementation for particle effects may need specific examples; RTP tuning for different grid sizes requires domain-specific validation

---

### Phase 4: Complete Game Roster (Scale to 7-8 Games)
**Rationale:** With architecture, patterns, and polish validated, scale to full game roster. This phase is primarily content creation (4-5 additional game configs) rather than new technical challenges. The critical validation here is performance with all games loaded simultaneously—memory profiling and animation performance testing are mandatory before completion.

**Delivers:**
- 4-5 additional game configurations (total 7-8 games)
- Unique themes per game using SF Symbols (creative constraint becomes differentiator)
- Wild and Scatter symbol implementations (special symbol types)
- Symbol animation library (bounce, pulse, glow effects using `.symbolEffect()`)
- Performance validation with all 7-8 games active (memory profiling, frame rate testing)

**Addresses features:**
- Multiple slot machines (7-8 total, meets industry minimum)
- Symbol variety with hierarchy (SF Symbols constraint)
- Wild/Scatter symbols (competitive feature)

**Avoids pitfalls:**
- Memory leaks with 7-8 ViewModels (profile with Instruments, validate deallocations)
- Particle effects overwhelming GPU (test simultaneous wins across games, enforce 2-3 emitter limit)
- Animation performance degradation (validate 60fps with all games loaded)
- LazyVGrid performance issues (fixed-height game cards, avoid shadows)

**Research flag:** SKIP — content creation using established patterns; no new technical challenges

---

### Phase 5: Retention Features (Daily Bonus, Streaks)
**Rationale:** Core gameplay and game roster complete; add retention mechanics that bring players back daily. These features are isolated from core loop (can be built in parallel with other phases if needed) but have business impact on engagement metrics.

**Delivers:**
- Daily bonus system (24-hour cooldown, fixed coin amount)
- Streak tracking (consecutive login days)
- Escalating streak bonuses (Day 1: 100 coins → Day 7: 1000 coins; 2x/3x/5x multipliers)
- Visual streak progress (calendar/counter UI)
- Push notification support (optional, user-controlled, daily bonus ready only)
- Settings screen (sound/haptic toggles, tutorial access)

**Addresses features:**
- Daily bonus (table stakes)
- Streak bonuses (differentiator)
- Settings/options (table stakes)

**Avoids pitfalls:**
- Push notification spam (conservative: daily bonus ready only, user opt-in)
- @AppStorage for streak data (validate no data loss on app termination)

**Research flag:** SKIP — standard iOS patterns for notifications and date-based logic

---

### Phase 6: App Store Compliance and Submission
**Rationale:** Final phase focuses on App Store requirements, particularly Guideline 5.3 compliance for social casino apps. This includes legal disclaimers, age rating, and description language that explicitly states no real money gambling.

**Delivers:**
- App Store compliant description with disclaimer: "This game does not offer real money gambling or an opportunity to win real money or prizes."
- 17+ age rating for "Simulated Gambling"
- Privacy policy (if collecting any analytics)
- App Store screenshots and preview video
- Beta testing with TestFlight (validation of compliance language clarity)
- Submission checklist review

**Avoids pitfalls:**
- App Store rejection under Guideline 5.3 (explicit disclaimers, no real prize language)
- Confusing monetization signals (no IAP for coins, no pay-to-win)

**Research flag:** NEEDS RESEARCH — review current 2026 App Store guidelines for Guideline 5.3 edge cases; analyze recent social casino app rejections

---

### Phase Ordering Rationale

- **Phase 1 first (not multi-game):** Architectural patterns (explicit animations, view decomposition, state machines) must be validated at small scale before adding complexity; fixing these patterns retroactively in 7-8 games is exponentially harder than getting them right in one game
- **Phase 2 before Phase 3:** Protocol-oriented architecture must exist before grid variations; multiple grid sizes without protocol abstraction leads to view duplication (anti-pattern)
- **Phase 3 before Phase 4:** Visual polish and particle system performance validation must happen before scaling to full game roster; if particle effects can't hit 60fps with 3 games, they'll fail with 8 games
- **Phase 4 as content sprint:** Once architecture and polish patterns proven, adding games is low-risk content creation that can be parallelized
- **Phase 5 can be parallel:** Daily bonus system is isolated from core loop; can be built alongside Phase 3 or 4 if needed
- **Phase 6 last:** Submission requirements can't be validated until full feature set exists; legal language depends on final implementation

**How this avoids pitfalls from research:**
- Establishing explicit animation patterns in Phase 1 prevents cumulative performance degradation in Phases 2-4
- Protocol-oriented architecture in Phase 2 prevents monolithic view duplication
- Memory profiling at each scale (1 game → 3 games → 7-8 games) catches leaks before they compound
- RTP validation per grid size in Phase 3 prevents game balance issues in Phase 4
- App Store compliance research in Phase 6 prevents rejection and launch delays

### Research Flags

**Phases likely needing deeper research during planning:**
- **Phase 3 (Grid Variations and Polish):** Metal shader implementation for particle effects—research may need specific SwiftUI integration examples and performance profiling methodology; RTP tuning for different grid sizes may need domain-specific validation
- **Phase 6 (App Store Compliance):** Guideline 5.3 compliance in 2026—research current App Store rejection case studies for social casino apps, validate legal disclaimer language

**Phases with standard patterns (skip research-phase):**
- **Phase 1 (Core Loop Foundation):** Core SwiftUI patterns well-documented; RNG needs validation testing but not additional research
- **Phase 2 (Multi-Game Architecture):** Protocol-oriented programming and MVVM extensively documented in Swift.org and Apple Developer docs
- **Phase 4 (Complete Game Roster):** Content creation using established patterns from Phase 2
- **Phase 5 (Retention Features):** Standard iOS notification and date-based logic patterns

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | All iOS 17 APIs verified via Apple Developer Documentation and authoritative 2025-2026 sources; zero dependencies requirement is achievable with native APIs |
| Features | HIGH | Table stakes and differentiators validated across multiple social casino industry sources; feature complexity estimates consistent across iOS development sources |
| Architecture | HIGH | MVVM + @Observable patterns confirmed by Apple docs; protocol-oriented design is Swift.org standard; state machine patterns verified via GameplayKit documentation |
| Pitfalls | MEDIUM-HIGH | Critical pitfalls (animation performance, type checker, @AppStorage limitations) confirmed by Apple Developer Forums and official docs; RTP/RNG domain knowledge from gambling industry sources (not iOS-specific) but principles apply |

**Overall confidence:** HIGH

Research is comprehensive across all four areas with authoritative sources. iOS 17 API availability confirmed via official Apple documentation. Architecture patterns (MVVM, protocol-oriented design, state machines) are industry standard with extensive documentation. Feature expectations validated across multiple social casino industry sources and iOS development best practices. Pitfalls are well-documented in Apple Developer Forums and community sources, with some domain-specific knowledge (RTP calculations, RNG statistical testing) drawn from gambling industry sources that apply to this simulator context.

### Gaps to Address

Areas where research was inconclusive or needs validation during implementation:

- **Metal shader particle effect performance budgets:** Research confirms Metal shaders run at 60fps minimum, but exact particle count limits for simultaneous effects across 7-8 games needs device-specific profiling (A13 vs A17 chip differences); **Handle in Phase 3** by profiling on oldest supported device and establishing per-device budgets
- **SF Symbols rendering stability with complex effects:** Some scattered reports of symbol effect combinations breaking rendering, but not comprehensively documented; **Handle in Phase 1** by creating symbol test harness that validates all planned symbols + effects render correctly
- **Exact animation timing for "slot machine feel":** Animation duration/easing curves that create authentic slot machine anticipation are UX-dependent, not technically documented; **Handle in Phase 1** via user testing and iteration on timing curves
- **RTP tuning for different grid sizes:** Mathematical RTP calculation methods documented, but optimal RTP ranges for casual vs experienced players in different grid sizes needs playtesting; **Handle in Phase 3** with statistical simulation + user feedback
- **App Store Guideline 5.3 edge cases in 2026:** Core compliance requirements documented, but edge cases for social casino apps in current 2026 enforcement climate may need updated case study research; **Handle in Phase 6** by reviewing recent rejection cases before submission
- **Accessibility requirements (VoiceOver for blind users):** Haptic feedback reliance for blind users and color contrast for slot symbols not deeply researched; **Handle during Phase 1-2 implementation** by following standard iOS accessibility guidelines

## Sources

### Stack Research (STACK.md)
**Primary sources (HIGH confidence):**
- Apple Developer Documentation: SwiftUI, `.sensoryFeedback()`, `KeyframeAnimator`, Metal shaders
- [What's new in SwiftUI for iOS 17](https://www.hackingwithswift.com/articles/260/whats-new-in-swiftui-for-ios-17)
- [SwiftUI Sensory Feedback](https://useyourloaf.com/blog/swiftui-sensory-feedback/)
- [Advanced Keyframe Animations in SwiftUI](https://blog.jacobstechtavern.com/p/swiftui-keyframe-animations)
- [How to add Metal shaders to SwiftUI views](https://www.hackingwithswift.com/quick-start/swiftui/how-to-add-metal-shaders-to-swiftui-views-using-layer-effects)

**Secondary sources (MEDIUM confidence):**
- [10 SwiftUI Performance Hacks Every Developer Should Know](https://medium.com/@avula.koti.realpage/10-swiftui-performance-hacks-every-developer-should-know-c400b3bc11ed)
- [Why MVVM Fails in SwiftUI](https://medium.com/@redhotbits/why-mvvm-fails-in-swiftui-47f73b05b458) — controversial take, flagged for validation

### Features Research (FEATURES.md)
**Primary sources (HIGH confidence):**
- [Best Social Casinos 2026: List of US Social Casinos](https://next.io/sweepstakes-casinos-us/social-casinos/)
- [Slot Machine Paylines Explained](https://www.cachecreek.com/slot-machine-paylines)
- [How to Play Online Slots in 2026 | DraftKings Casino](https://casino.draftkings.com/how-to-play-online-slots)
- [Slot Game Optimization: Boost Player Retention & UX](https://www.gammastack.com/blog/slot-game-optimization-increasing-player-retention-through-ux-design/)

**Secondary sources (MEDIUM confidence):**
- [Dark UX: The Elements of The Video Gambling Experience](https://uxmag.com/articles/dark-ux-the-elements-of-the-video-gambling-experience)
- [Big Tech Reshapes Social Slots & Sweepstakes Ads in 2026](https://news.worldcasinodirectory.com/big-tech-redefines-social-slots-and-sweepstakes-casino-advertising-in-2026-121596)

### Architecture Research (ARCHITECTURE.md)
**Primary sources (HIGH confidence):**
- [Understanding @Observable in iOS 17+](https://medium.com/@sayefeddineh/understanding-observable-in-ios-17-the-future-of-swiftui-state-management-9085fe9c3ed8)
- [Swift Documentation: Protocols](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/protocols/)
- [GKStateMachine - Apple Developer Documentation](https://developer.apple.com/documentation/gameplaykit/gkstatemachine)
- [Best Project Structure for SwiftUI](https://medium.com/@omarbasaleh2/best-project-structure-for-swiftui-ef03d68da642)

**Secondary sources (MEDIUM confidence):**
- [Building UI Testing Architecture for a SwiftUI Slot Machine Game](https://medium.com/@KelCodes/building-ui-testing-architecture-for-a-swiftui-slot-machine-game-8400792db4e3)
- [Writing a slot machine game: Rules, paylines, and symbols](https://kld.dev/slot-machine-1/)

### Pitfalls Research (PITFALLS.md)
**Primary sources (HIGH confidence):**
- Apple Developer Forums: [Memory Leaks with SwiftUI](https://developer.apple.com/forums/thread/682901), [Type-checking issues](https://developer.apple.com/forums/thread/652691)
- [Why Swift's Type Checker Is So Slow](https://danielchasehooper.com/posts/why-swift-is-slow/)
- [GameplayKit Programming Guide: Randomization](https://developer.apple.com/library/archive/documentation/General/Conceptual/GameplayKit_Guide/RandomSources.html)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

**Secondary sources (MEDIUM confidence):**
- [RTP Decoded: The Smart Player's Guide to Slot Machine Success](https://www.casino.org/blog/return-to-player-decoded/)
- [SwiftUI Scroll Performance: The 120FPS Challenge](https://blog.jacobstechtavern.com/p/swiftui-scroll-performance-the-120fps)

---
*Research completed: 2026-02-12*
*Ready for roadmap: YES*
