# Architecture Patterns: iOS Social Casino Slot Machine App

**Domain:** Multi-game social casino slot machine (iOS 17+)
**Researched:** 2026-02-12
**Overall Confidence:** MEDIUM-HIGH

## Recommended Architecture

### High-Level Structure

```
SwiftUI App (MVVM + Protocol-Oriented Design)
├── Presentation Layer (Views)
├── State Management Layer (@Observable ViewModels + State Machine)
├── Game Engine Layer (Protocol-based, configurable)
└── Data Layer (@AppStorage persistence)
```

**Rationale:** iOS 17+ SwiftUI apps benefit from the new `@Observable` macro for cleaner state management, MVVM for separation of concerns (practically built into SwiftUI), and protocol-oriented programming for game configuration flexibility across 7-8 different slot variants.

---

## Component Boundaries

### 1. App Entry & Navigation

| Component | Responsibility | Communicates With | Technology |
|-----------|---------------|-------------------|------------|
| `CasinoApp` | App lifecycle, entry point | `AppCoordinator` | `@main App` |
| `AppCoordinator` | Navigation state, routing | `LobbyView`, `GameContainerView` | `@Observable` class with `@State` in root |
| `AppStorageManager` | Centralized persistence | All ViewModels | `@AppStorage` wrapper |

**Data Flow:** App → Coordinator (holds navigation state) → Views (read navigation, trigger transitions)

### 2. Lobby Layer

| Component | Responsibility | Communicates With | Technology |
|-----------|---------------|-------------------|------------|
| `LobbyView` | Display game grid, handle selection | `LobbyViewModel`, `GameCard` | SwiftUI View |
| `LobbyViewModel` | Manage available games list, user balance | `GameRegistry`, `AppStorageManager` | `@Observable` class |
| `GameCard` | Reusable game tile component | `GameConfiguration` (read-only) | SwiftUI View |
| `GameRegistry` | Central registry of all game configurations | `GameConfiguration` protocols | Singleton or static |

**Data Flow:** Registry → ViewModel → View → User Interaction → Coordinator (navigation)

### 3. Game Engine Layer (Core)

| Component | Responsibility | Communicates With | Technology |
|-----------|---------------|-------------------|------------|
| `GameConfiguration` | Protocol defining game rules (grid size, symbols, paylines, RTP) | Concrete game configs | Protocol |
| `SymbolConfiguration` | Protocol defining symbol appearance/value | SF Symbol mapping | Protocol |
| `PaylineEngine` | Calculate wins across configurable paylines | `GameConfiguration`, `ReelGrid` | Struct/Class |
| `ReelGrid` | Manage grid state (3x3, 5x3, 4x4) | `Symbol` array | Struct |
| `SpinEngine` | RNG, reel stopping logic, win calculation | `GameConfiguration`, `PaylineEngine` | Struct |
| `GameStateMachine` | Manage game states (idle, spinning, stopped, evaluating, paying) | `GameViewModel` | Enum-based FSM |

**Key Design:** Protocol-oriented. Each game (Classic777, FruitBurst, DiamondLuxe, etc.) conforms to `GameConfiguration` protocol with different parameters. Engines operate on protocols, not concrete types.

**Data Flow:** Configuration (static) → Engine (stateless calculation) → ViewModel (state holder) → View (display)

### 4. Game View Layer

| Component | Responsibility | Communicates With | Technology |
|-----------|---------------|-------------------|------------|
| `GameContainerView` | Host game-specific UI, controls, balance | `GameViewModel` | SwiftUI View |
| `ReelGridView` | Display reel grid (reusable for 3x3, 5x3, 4x4) | `GameViewModel.reelGrid` | SwiftUI View with `LazyVGrid` |
| `ReelSymbolView` | Single symbol display with animation | `Symbol` | SwiftUI View |
| `SpinButton` | Trigger spin with bet amount | `GameViewModel` | SwiftUI View |
| `GameControlsView` | Bet adjustment, autoplay, info | `GameViewModel` | SwiftUI View |
| `WinAnimationView` | Highlight winning paylines | `GameViewModel.winResult` | SwiftUI View with animation |

**Data Flow:** ViewModel (publishes state) → View (observes, renders) → User Input → ViewModel (updates state)

### 5. Game State Management

| Component | Responsibility | Communicates With | Technology |
|-----------|---------------|-------------------|------------|
| `GameViewModel` | Hold game state, coordinate spin lifecycle | `SpinEngine`, `GameStateMachine`, `AppStorageManager` | `@Observable` class |
| `GameState` | Enum representing FSM states | `GameViewModel` | Enum |
| `SpinResult` | Value type holding spin outcome | `GameViewModel` | Struct |
| `WinResult` | Winning paylines, symbols, payout | `GameViewModel` | Struct |

**State Machine Flow:**
```
Idle → Spinning → Evaluating → [Win/Loss] → PayingOut → Idle
                              ↓
                           Bonus (future)
```

**Data Flow:** User action → ViewModel updates `GameState` → State machine validates transition → Engine calculates result → ViewModel updates observables → View re-renders

### 6. Animation Layer

| Component | Responsibility | Communicates With | Technology |
|-----------|---------------|-------------------|------------|
| `ReelSpinAnimator` | Coordinate reel spin animation timing | `ReelGridView` | `withAnimation`, state-driven |
| `WinAnimationCoordinator` | Sequence win celebrations | `WinAnimationView` | `withAnimation` + `Task.sleep` |
| `SymbolTransitionModifier` | Blur/scale during spin | `ReelSymbolView` | Custom `ViewModifier` |

**Animation Strategy:** State-driven animations using SwiftUI's `withAnimation`. ViewModel exposes `@Published` booleans (`isSpinning`, `isShowingWin`) that trigger view animations. Reel spin uses rapid state updates with blur effect + final reveal.

**Data Flow:** ViewModel state change → `withAnimation` wraps view update → SwiftUI interpolates

---

## Patterns to Follow

### Pattern 1: Protocol-Oriented Game Configuration
**What:** Define game variants via protocol conformance, not inheritance.

**When:** Creating each of 7-8 slot games with different grids, symbols, paylines.

**Example:**
```swift
protocol GameConfiguration {
    var id: UUID { get }
    var name: String { get }
    var theme: GameTheme { get }
    var gridSize: GridSize { get } // .threeByThree, .fiveByThree, .fourByFour
    var symbols: [SymbolConfiguration] { get }
    var paylines: [Payline] { get }
    var betLimits: ClosedRange<Int> { get }
    var rtp: Double { get } // Return to player %
}

struct Classic777Config: GameConfiguration {
    let id = UUID()
    let name = "Classic 777"
    let theme = GameTheme(colors: [.red, .gold], style: .retro)
    let gridSize: GridSize = .threeByThree
    let symbols: [SymbolConfiguration] = [
        SymbolConfig(sfSymbol: "star.fill", value: 100, weight: 0.05),
        SymbolConfig(sfSymbol: "crown.fill", value: 50, weight: 0.10),
        // ...
    ]
    let paylines: [Payline] = PaylinePatterns.threeByThreeStandard
    let betLimits = 10...100
    let rtp = 0.96
}
```

**Benefits:** New games added without modifying engine code. Easy A/B testing. Clear separation of data and logic.

### Pattern 2: @Observable for State Management (iOS 17+)
**What:** Use `@Observable` macro instead of `ObservableObject` + `@Published`.

**When:** Managing game state, lobby state, app coordination.

**Example:**
```swift
@Observable
class GameViewModel {
    var currentState: GameState = .idle
    var reelGrid: ReelGrid
    var balance: Int
    var currentBet: Int = 10
    var lastWin: WinResult?

    private let engine: SpinEngine
    private let config: GameConfiguration

    func spin() {
        guard currentState == .idle else { return }
        currentState = .spinning

        Task {
            let result = await engine.performSpin(bet: currentBet, config: config)
            await MainActor.run {
                self.reelGrid = result.grid
                self.currentState = .evaluating
                evaluateWin(result)
            }
        }
    }
}

// In View:
struct GameContainerView: View {
    @State private var viewModel: GameViewModel // @State instead of @StateObject

    var body: some View {
        ReelGridView(grid: viewModel.reelGrid) // Auto-observes changes
            .disabled(viewModel.currentState != .idle)
    }
}
```

**Benefits:** Less boilerplate, better performance (only observes used properties), cleaner syntax.

### Pattern 3: State Machine for Game Lifecycle
**What:** Enum-based finite state machine to manage spin lifecycle.

**When:** Coordinating async operations (spin animation → result calculation → win animation).

**Example:**
```swift
enum GameState {
    case idle
    case spinning
    case evaluating
    case celebrating(WinResult)
    case insufficient_funds

    mutating func transition(to newState: GameState) -> Bool {
        switch (self, newState) {
        case (.idle, .spinning): return true
        case (.spinning, .evaluating): return true
        case (.evaluating, .celebrating): return true
        case (.evaluating, .idle): return true // no win
        case (.celebrating, .idle): return true
        case (_, .insufficient_funds): return true
        default: return false
        }
    }
}
```

**Benefits:** Prevents invalid state transitions (can't spin while spinning), clear sequencing, easier testing.

### Pattern 4: Reusable View Composition
**What:** Build complex UIs from small, configurable SwiftUI views.

**When:** Creating reel grids that work for 3x3, 5x3, 4x4 layouts.

**Example:**
```swift
struct ReelGridView: View {
    let grid: ReelGrid
    let isSpinning: Bool

    var body: some View {
        LazyVGrid(columns: grid.columns, spacing: 8) {
            ForEach(grid.symbols) { symbol in
                ReelSymbolView(symbol: symbol, isSpinning: isSpinning)
            }
        }
    }
}

struct ReelSymbolView: View {
    let symbol: Symbol
    let isSpinning: Bool

    var body: some View {
        Image(systemName: symbol.sfSymbolName)
            .font(.system(size: 60))
            .foregroundStyle(symbol.color)
            .blur(radius: isSpinning ? 10 : 0)
            .scaleEffect(isSpinning ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isSpinning)
    }
}
```

**Benefits:** Single reel view handles all grid sizes, easy to theme, testable in isolation.

### Pattern 5: Centralized @AppStorage Management
**What:** Wrapper class for all persistence to avoid scattered `@AppStorage` properties.

**When:** Persisting balance, game stats, settings.

**Example:**
```swift
@Observable
class AppStorageManager {
    @AppStorage("user_balance") var balance: Int = 10000
    @AppStorage("total_spins") var totalSpins: Int = 0
    @AppStorage("biggest_win") var biggestWin: Int = 0

    func deductBet(_ amount: Int) {
        balance -= amount
        totalSpins += 1
    }

    func addWinnings(_ amount: Int) {
        balance += amount
        if amount > biggestWin {
            biggestWin = amount
        }
    }
}
```

**Benefits:** Single source of truth, easy to reset/debug, clear persistence contract.

---

## Anti-Patterns to Avoid

### Anti-Pattern 1: Hardcoded Game Logic in Views
**What goes wrong:** Embedding spin logic, win calculation, or state transitions directly in SwiftUI views.

**Why bad:** Untestable, duplicated across games, breaks MVVM separation.

**Instead:** Keep views dumb. All logic in ViewModel or Engine layer. Views only render and forward user actions.

### Anti-Pattern 2: ObservableObject + @Published (iOS 17+)
**What goes wrong:** Using old `ObservableObject` protocol when targeting iOS 17+.

**Why bad:** More boilerplate, worse performance (observes all `@Published` properties), outdated pattern.

**Instead:** Use `@Observable` macro with `@State` instead of `@StateObject`/`@ObservedObject`.

### Anti-Pattern 3: Monolithic GameView for Each Game
**What goes wrong:** Creating `Classic777View`, `FruitBurstView`, etc., each duplicating reel grid, controls, animations.

**Why bad:** Massive code duplication, inconsistent UX, maintenance nightmare.

**Instead:** Single `GameContainerView` that accepts a `GameConfiguration`. Shared components (`ReelGridView`, `GameControlsView`) adapt via configuration.

### Anti-Pattern 4: Animation State in Multiple Places
**What goes wrong:** `isSpinning` in view, `isAnimating` in ViewModel, `animationPhase` in coordinator.

**Why bad:** Desynchronization, animation glitches, complex debugging.

**Instead:** Single source of truth for animation state in ViewModel. Views observe and animate reactively.

### Anti-Pattern 5: Synchronous Spin Logic
**What goes wrong:** Blocking main thread during RNG calculation, payline evaluation.

**Why bad:** Janky UI, frozen animations, poor UX.

**Instead:** Async spin engine with `Task`/`async-await`. Update ViewModel on `@MainActor` after calculation.

---

## File/Folder Structure Recommendation

```
CasinoGame/
├── CasinoGameApp.swift                 // @main entry point
│
├── Core/
│   ├── Coordination/
│   │   └── AppCoordinator.swift        // Navigation state
│   ├── Persistence/
│   │   └── AppStorageManager.swift     // Centralized @AppStorage
│   └── Extensions/
│       ├── Color+Theme.swift           // Theme colors as Color extension
│       └── View+Modifiers.swift        // Custom view modifiers
│
├── Models/
│   ├── GameState.swift                 // FSM enum
│   ├── ReelGrid.swift                  // Grid data structure
│   ├── Symbol.swift                    // Symbol model
│   ├── Payline.swift                   // Payline pattern
│   ├── SpinResult.swift                // Spin outcome
│   └── WinResult.swift                 // Win data
│
├── GameEngine/
│   ├── Protocols/
│   │   ├── GameConfiguration.swift     // Protocol for game configs
│   │   └── SymbolConfiguration.swift   // Protocol for symbols
│   ├── Configurations/
│   │   ├── Classic777Config.swift      // Game 1
│   │   ├── FruitBurstConfig.swift      // Game 2
│   │   ├── DiamondLuxeConfig.swift     // Game 3
│   │   ├── MysticGemsConfig.swift      // Game 4
│   │   ├── LuckyStrikeConfig.swift     // Game 5
│   │   ├── GoldenFortuneConfig.swift   // Game 6
│   │   └── MegaJackpotConfig.swift     // Game 7
│   ├── GameRegistry.swift              // Registry of all configs
│   ├── SpinEngine.swift                // RNG + spin logic
│   ├── PaylineEngine.swift             // Win calculation
│   └── PaylinePatterns.swift           // Predefined payline arrays
│
├── Features/
│   ├── Lobby/
│   │   ├── LobbyView.swift
│   │   ├── LobbyViewModel.swift
│   │   └── Components/
│   │       ├── GameCard.swift
│   │       └── BalanceHeader.swift
│   │
│   └── Game/
│       ├── GameContainerView.swift
│       ├── GameViewModel.swift
│       └── Components/
│           ├── ReelGridView.swift      // Reusable grid (all sizes)
│           ├── ReelSymbolView.swift    // Single symbol
│           ├── SpinButton.swift
│           ├── GameControlsView.swift
│           ├── WinAnimationView.swift
│           └── PaylineOverlay.swift
│
├── Animations/
│   ├── ReelSpinAnimator.swift          // Spin animation coordinator
│   ├── WinAnimationCoordinator.swift   // Win celebration sequence
│   └── Modifiers/
│       ├── SpinningModifier.swift      // Blur/scale during spin
│       └── WinHighlightModifier.swift  // Pulse/glow on win
│
└── Resources/
    └── Theme/
        ├── GameTheme.swift             // Theme data structure
        └── ThemeColors.swift           // Color constants
```

**Rationale:**
- **By Feature:** `Lobby/` and `Game/` at top level for clarity (not dumping grounds).
- **By Layer:** `Models/`, `GameEngine/`, `Animations/` separate concerns.
- **Game Configs Grouped:** All 7-8 game configurations in `GameEngine/Configurations/`.
- **Reusable Components:** `Components/` subfolders under features avoid duplication.
- **Extensions Separate:** Avoid polluting main folders with helpers.

---

## Scalability Considerations

| Concern | At Launch (7-8 games) | At Growth (20+ games) | At Scale (100+ games, multiplayer) |
|---------|----------------------|----------------------|-------------------------------------|
| **Game Configuration** | Protocol-based configs in local files | Move configs to remote JSON/Firebase | Server-driven UI with downloaded configs |
| **Persistence** | @AppStorage for balance/stats | Add CoreData/SwiftData for history | Backend sync with CloudKit/Firebase |
| **Animation Performance** | SwiftUI animations for 3x3 to 5x3 grids | Consider SpriteKit for 7x7+ complex grids | Metal-based rendering for advanced effects |
| **State Management** | @Observable ViewModels | Same pattern, ensure proper scoping | Add state caching, ViewModel pooling |
| **Build Time** | Single Xcode project | Modularize into Swift Packages (GameEngine, UI) | Full modular architecture, feature flags |

**Immediate Architecture (Recommended for Launch):**
- Protocol-oriented game configs
- @Observable + MVVM
- Pure SwiftUI animations
- @AppStorage persistence
- Single Xcode project with folder structure above

**Growth Path:**
1. Extract `GameEngine/` to Swift Package when reuse across apps needed.
2. Add remote config loading when games update frequently.
3. Consider SpriteKit for specific high-performance game types (7x7 grids).

---

## Suggested Build Order (Dependencies)

### Phase 1: Core Infrastructure (No UI Dependencies)
**Build First:**
1. `Models/` (Symbol, ReelGrid, Payline, SpinResult, WinResult, GameState)
2. `GameEngine/Protocols/` (GameConfiguration, SymbolConfiguration)
3. `Core/Persistence/AppStorageManager.swift`
4. `PaylineEngine.swift` (pure calculation logic)
5. `SpinEngine.swift` (RNG + win calculation)

**Why:** These are dependency-free and testable in isolation. Unit tests can validate engine logic before any UI exists.

### Phase 2: First Game Configuration (Simplest)
**Build Next:**
6. `GameEngine/Configurations/Classic777Config.swift` (3x3 grid, simplest)
7. `PaylinePatterns.swift` (start with 3x3 patterns)
8. `GameRegistry.swift` (register Classic777 only)

**Why:** Validates that protocol design works for real game. Allows testing with concrete data.

### Phase 3: Core UI Components (Reusable)
**Build Next:**
9. `Features/Game/Components/ReelSymbolView.swift` (single symbol display)
10. `Features/Game/Components/ReelGridView.swift` (grid layout)
11. `Core/Extensions/Color+Theme.swift` (theme colors)
12. `Animations/Modifiers/SpinningModifier.swift` (blur/scale effect)

**Why:** Bottom-up UI. Start with smallest reusable pieces. Test in SwiftUI previews.

### Phase 4: Game State Management
**Build Next:**
13. `Features/Game/GameViewModel.swift` (integrate engine + state machine)
14. `Core/Coordination/AppCoordinator.swift` (navigation state)

**Why:** ViewModel depends on engine (Phase 1) and needs to drive UI (Phase 3).

### Phase 5: Game View Integration
**Build Next:**
15. `Features/Game/Components/SpinButton.swift`
16. `Features/Game/Components/GameControlsView.swift`
17. `Features/Game/GameContainerView.swift` (assemble all game components)

**Why:** Assemble working game screen. Can now test full spin cycle.

### Phase 6: Win Animations
**Build Next:**
18. `Animations/WinAnimationCoordinator.swift`
19. `Features/Game/Components/WinAnimationView.swift`
20. `Animations/Modifiers/WinHighlightModifier.swift`

**Why:** Depends on working game to test. Polish layer.

### Phase 7: Lobby (Entry Point)
**Build Next:**
21. `Features/Lobby/Components/GameCard.swift`
22. `Features/Lobby/LobbyViewModel.swift`
23. `Features/Lobby/LobbyView.swift`

**Why:** Lobby depends on GameRegistry having games. Navigation depends on AppCoordinator.

### Phase 8: Additional Games (Parallel)
**Build Last:**
24-30. Remaining 6-7 game configurations (can be done in parallel)

**Why:** Once one game works, rest are data variations. Team can parallelize.

### Phase 9: App Entry & Polish
31. `CasinoGameApp.swift` (wire up coordinator)
32. Theming/refinements

**Dependency Graph:**
```
Models ──┐
         ├──→ GameEngine Protocols ──→ Configs ──→ Registry ──┐
         │                                                     │
         └──→ Core Components (UI) ──→ ViewModel ←────────────┤
                                          │                    │
                                          ↓                    │
                                    Game View ←────────────────┤
                                          ↓                    │
                                      Lobby ←──────────────────┘
                                          ↓
                                        App
```

**Critical Path:** Models → Engine → ViewModel → Game View (must be sequential)
**Parallelizable:** UI components, animations, additional game configs

---

## Data Flow Summary

### Lobby to Game Flow
```
User taps GameCard
  → LobbyView calls viewModel.selectGame(config)
  → LobbyViewModel updates AppCoordinator.selectedGame
  → AppCoordinator.selectedGame published change triggers navigation
  → GameContainerView appears with GameViewModel(config: selectedGame)
```

### Spin Flow
```
User taps SpinButton
  → GameViewModel.spin() called
  → ViewModel updates currentState = .spinning
  → View observes state change, triggers blur animation
  → Task { SpinEngine.performSpin() } runs async
  → Engine returns SpinResult
  → ViewModel updates reelGrid on @MainActor
  → ViewModel transitions to .evaluating
  → PaylineEngine calculates wins
  → ViewModel transitions to .celebrating(WinResult) or .idle
  → View observes state, shows win animation or returns to idle
```

### Persistence Flow
```
GameViewModel.spin()
  → AppStorageManager.deductBet(currentBet)
  → @AppStorage writes to UserDefaults
  → Balance updated across all observers

Win detected
  → AppStorageManager.addWinnings(amount)
  → @AppStorage writes to UserDefaults
  → Balance + stats updated
```

---

## Testing Strategy

### Unit Tests (Phase 1 Components)
- `PaylineEngine`: Test all payline patterns with mock grids
- `SpinEngine`: Test RNG distribution, win frequency matches RTP
- `GameState`: Test state machine transition validation
- `GameConfiguration`: Test each config has valid data

### Integration Tests (Phase 4+)
- `GameViewModel`: Test spin lifecycle (idle → spinning → evaluating → idle)
- `AppStorageManager`: Test balance deduction/addition, persistence

### UI Tests (Phase 7+)
- Test lobby → game navigation
- Test spin button disabled during spin
- Test balance updates after win

**Note:** See [Building UI Testing Architecture for a SwiftUI Slot Machine Game](https://medium.com/@KelCodes/building-ui-testing-architecture-for-a-swiftui-slot-machine-game-8400792db4e3) for comprehensive SwiftUI game testing patterns.

---

## Confidence Assessment

| Area | Confidence | Rationale |
|------|-----------|-----------|
| **MVVM + @Observable** | HIGH | Apple's official recommendation for iOS 17+ SwiftUI, multiple authoritative sources confirm pattern |
| **Protocol-Oriented Config** | HIGH | Swift.org documentation, widespread community adoption, matches Apple's POP emphasis |
| **State Machine Pattern** | HIGH | GameplayKit documentation, multiple Swift FSM libraries, game dev standard |
| **File Structure** | MEDIUM-HIGH | Based on community best practices (Medium articles, iOS standards repos), some variation exists |
| **Animation Strategy** | MEDIUM | SwiftUI animation docs are authoritative, but slot-specific patterns are community-based (GitHub examples) |
| **Payline Calculation** | HIGH | Casino industry standard algorithms, multiple gambling education sources |
| **Scalability Recommendations** | MEDIUM | Based on general iOS architecture patterns, not slot-specific at scale |

**Verification Notes:**
- @Observable patterns verified via [Apple Developer Documentation](https://developer.apple.com/documentation/swiftui/animations) and multiple 2025-2026 sources
- Protocol-Oriented Programming verified via [Swift.org Protocols Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/protocols/)
- State machine patterns verified via [Apple GameplayKit GKStateMachine](https://developer.apple.com/documentation/gameplaykit/gkstatemachine)
- Payline algorithms verified via industry sources (casino education sites)

**Low Confidence Areas Requiring Validation:**
- Exact animation timing for "slot machine feel" (requires UX testing)
- Performance of SwiftUI animations at 7x7 grid sizes (may need SpriteKit testing)
- Optimal RNG distribution tuning for perceived fairness (requires playtesting)

---

## Sources

### SwiftUI Architecture & State Management
- [Understanding @Observable in iOS 17+: The Future of SwiftUI State Management](https://medium.com/@sayefeddineh/understanding-observable-in-ios-17-the-future-of-swiftui-state-management-9085fe9c3ed8)
- [iOS 17+ SwiftUI State Management: An Updated Comprehensive Guide (2025)](https://zoewave.medium.com/new-swiftui-state-management-3a6c9b737724)
- [Mastering the Model Layer: Iron-Clad State Management in Model-Driven Apps](https://getstream.io/blog/mvvm-state-management/)
- [How to Build iOS Apps with SwiftUI](https://oneuptime.com/blog/post/2026-02-02-swiftui-ios-apps/view)
- [SwiftUI Cookbook: Best Practices for State Management in SwiftUI](https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/8-best-practices-for-state-management-in-swiftui)
- [Sharing SwiftUI state with @Observable](https://www.hackingwithswift.com/books/ios-swiftui/sharing-swiftui-state-with-observable)

### Protocol-Oriented Programming
- [Protocol-oriented programming](https://www.hackingwithswift.com/sixty/9/5/protocol-oriented-programming)
- [SwiftUI and Protocols: Integrating Protocol-Oriented Programming in Modern iOS Development](https://namitgupta.com/swiftui-and-protocols-integrating-protocol-oriented-programming-in-modern-ios-development)
- [Swift Documentation: Protocols](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/protocols/)
- [Protocol-Oriented Programming in Swift: Design Patterns and Best Practices](https://medium.com/@priyans05/protocol-oriented-programming-in-swift-design-patterns-and-best-practices-70b2ee030471)

### State Machines in Swift
- [Creating a state machine in Swift](https://rderik.com/blog/creating-a-state-machine-in-swift/)
- [State Machines in Swift using enums](https://www.splinter.com.au/2019/04/10/swift-state-machines-with-enums/)
- [GKStateMachine - Apple Developer Documentation](https://developer.apple.com/documentation/gameplaykit/gkstatemachine)
- [State · Design Patterns Revisited · Game Programming Patterns](https://gameprogrammingpatterns.com/state.html)
- [SwiftUI — MVVM with a StateMachine](https://medium.com/@BIT_OFIT/swiftui-mvvm-with-a-statemachine-46530b2903b9)

### SwiftUI Project Structure
- [Best Project Structure for SwiftUI](https://medium.com/@omarbasaleh2/best-project-structure-for-swiftui-ef03d68da642)
- [Implementing MVVM in SwiftUI with Organized Folder Structures](https://medium.com/@rogeriocpires_128/implementing-mvvm-in-swiftui-with-organized-folder-structures-bc86845eead8)
- [iOS-Project-Standards: Project Structure](https://github.com/BottleRocketStudios/iOS-Project-Standards/blob/main/Project%20Structure/Project%20Structure.md)
- [Structuring Swift code](https://www.swiftbysundell.com/articles/structuring-swift-code/)

### SwiftUI Reusable Components
- [SwiftUI Cookbook: Creating Reusable SwiftUI Components](https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/8-creating-reusable-swiftui-components)
- [View Composition using ViewModifiers in SwiftUI](https://www.avanderlee.com/swiftui/view-composition-viewmodifiers/)
- [Building Reusable Views and Components in SwiftUI](https://medium.com/@mhamdouchi/building-reusable-views-and-components-in-swiftui-1d62392c1cbd)

### Slot Machine Game Development
- [Building UI Testing Architecture for a SwiftUI Slot Machine Game](https://medium.com/@KelCodes/building-ui-testing-architecture-for-a-swiftui-slot-machine-game-8400792db4e3)
- [How to Create a Slot Machine Game? (2026 Guide)](https://sdlccorp.com/post/how-to-create-a-slot-machine-game-2026-guide/)
- [Key Components of a Scalable Casino Game Architecture](https://sdlccorp.com/post/key-components-of-a-scalable-casino-game-architecture/)
- [Slot Game Development 2025: Build Profitable Casino Slots](https://symphony-solutions.com/insights/slot-game-development-guide)

### Payline Algorithms
- [Writing a slot machine game: Rules, paylines, and symbols](https://kld.dev/slot-machine-1/)
- [Slot Machine Paylines Explained](https://www.cachecreek.com/slot-machine-paylines)
- [Get To Know Different Payline Configurations in Online Slots](https://casinogrounds.com/blog/payline-configurations-in-online-slots/)
- [Slot Paylines and How They Work in Universal Slot Machines](https://www.vegasslotsonline.com/features/paylines/)

### SwiftUI Animations
- [Animations - Apple Developer Documentation](https://developer.apple.com/documentation/swiftui/animations)
- [Understanding How to Animate in SwiftUI](https://www.dummies.com/article/technology/programming-web-design/app-development/understanding-how-to-animate-in-swiftui-274231/)
- [Fixing State Management, UI Rendering Delays, and Animation Issues in SwiftUI](https://www.mindfulchase.com/explore/troubleshooting-tips/fixing-state-management,-ui-rendering-delays,-and-animation-issues-in-swiftui.html)
