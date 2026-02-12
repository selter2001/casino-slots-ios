---
phase: 01-foundation-architecture
plan: 02
subsystem: ui-lobby
tags: [swiftui, animations, navigation, audio, timelineview]

requires:
  - phase: 01-01
    provides: models, game engine, project scaffold
provides:
  - Complete lobby UI with game card navigation
  - Slot game views with professional reel animations
  - Staggered reel stop with TimelineView vertical scrolling
  - Audio feedback via AVAudioEngine synthesized tones
  - Haptic feedback integration
  - Persistent coin balance display
affects: [02-01-game-roster]

tech-stack:
  added: [AVAudioEngine, TimelineView, NavigationStack]
  patterns: [TimelineView for continuous animation, Task-based async, gradient mask clipping]

key-files:
  created:
    - CasinoGame/CasinoGame/Features/Shared/Views/CoinBalanceView.swift
    - CasinoGame/CasinoGame/Features/Lobby/Views/LobbyView.swift
    - CasinoGame/CasinoGame/Features/Lobby/Views/GameCardView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/SymbolView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/ReelView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/ReelGridView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/BetControlView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/SpinButton.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/SlotGameView.swift
    - CasinoGame/CasinoGame/Features/Shared/Utilities/SoundManager.swift
  modified:
    - CasinoGame/CasinoGame/App/CasinoGameApp.swift
    - CasinoGame/CasinoGame.xcodeproj/project.pbxproj

key-decisions:
  - "TimelineView for reel animation — frame-accurate continuous scrolling at 60fps"
  - "AVAudioEngine with synthesized tones — no bundled audio files needed"
  - "Cubic ease-out for reel deceleration — natural slot machine stopping feel"
  - "Landing strip pattern — seamless transition from spinning to stopping phase"
  - "Gradient mask on reel edges — classic slot machine window effect"
  - "6 distinct SF Symbols (heart, star, square, 7.circle, diamond, crown) for visual variety"

patterns-established:
  - "TimelineView(.animation) for physics-based continuous animations"
  - "Phase enum (idle/spinning/stopping) for complex animation state machines"
  - "Landing strip technique for smooth scroll-to-target deceleration"
  - "AVAudioEngine singleton with programmatic tone generation"
  - "Static NumberFormatter pattern for formatted displays"

duration: ~25min (including 3 iteration rounds on reel animation)
completed: 2026-02-12
---

# Phase 1 Plan 2: UI Views, Reel Animations & Lobby Summary

**Complete casino UI with professional vertical-scrolling reel animation, audio feedback, lobby navigation, and full game flow.**

## Performance
- Duration: ~25 minutes (including animation iteration)
- Tasks completed: 3/3 (2 auto + 1 checkpoint)
- Files created: 10, modified: 2
- Verification: BUILD SUCCEEDED, user-approved at checkpoint
- Animation iterations: 3 rounds (blur → symbol cycling → TimelineView scrolling)

## Accomplishments

**Lobby & Navigation:**
- LobbyView with Deep Navy background, gold title, coin balance header
- GameCardView with glass-effect styling, grid size badge
- NavigationStack with Route-based navigation to slot game
- Back navigation via standard iOS nav bar

**Slot Game Views:**
- SlotGameView composing all sub-views with win display
- ReelGridView managing staggered stop timing (0.25s per reel, left-to-right)
- BetControlView with +/- buttons (10-1000 range, step 10)
- SpinButton with gold gradient, disabled state, press animation
- CoinBalanceView with animated numeric text transitions

**Professional Reel Animation (TimelineView):**
- Continuous vertical scrolling at 1500px/sec through repeating symbol strip
- Frame-accurate rendering via TimelineView(.animation)
- Three-phase state machine: idle → spinning → stopping
- Landing strip technique: seamless transition from spin to deceleration
- Cubic ease-out deceleration through random symbols onto target result
- Gradient mask at top/bottom edges for slot machine window effect
- Spring bounce on landing for satisfying stop feel

**Audio (SoundManager):**
- AVAudioEngine with programmatic sine wave generation
- Spin start: rising 3-note whoosh (300→450→600 Hz)
- Reel stop: percussive click (800 Hz)
- Win: ascending C-E-G chord
- Big win: full C-E-G-C octave fanfare
- Bet change: subtle tick

**Symbol System:**
- 6 visually distinct SF Symbols: heart.fill, star.fill, square.fill, 7.circle.fill, diamond.fill, crown.fill
- Winning symbol highlighting with glow, pulse animation, brightness boost
- Hierarchical symbol rendering for visual depth

## Task Commits

1. **Build lobby views and navigation shell** — 765027d (feat)
   - LobbyView, GameCardView, CoinBalanceView, CasinoGameApp navigation
   - Verified: BUILD SUCCEEDED

2. **Build slot game views with reel animations** — c572770 (feat)
   - All slot game views, haptic integration
   - Verified: BUILD SUCCEEDED

3. **Improve animations, add audio, fix symbols** — 9eb1efe (fix)
   - SoundManager added, SymbolView win animation fixed, symbols made more distinct
   - Verified: BUILD SUCCEEDED

4. **Fix reel flickering bug** — 4229f34 (fix)
   - Removed broken recursive DispatchQueue cycling

5. **Replace with visible symbol cycling** — 45c2c40 (fix)
   - Task-based rapid symbol changes (intermediate attempt)

6. **Professional reel animation** — 0431d24 (feat)
   - TimelineView vertical scrolling with deceleration and landing strip
   - Verified: BUILD SUCCEEDED, user-approved

## Deviations from Plan

- **ReelView animation**: Plan specified blur + offset. Iterated through 3 approaches before landing on TimelineView-based vertical scrolling (user feedback driven).
- **Audio added**: Original plan was haptic-only. User requested audio during checkpoint — added SoundManager with synthesized tones.
- **Bundle ID changed**: com.example.CasinoGame → com.wojciecholszak.CasinoGame for device deployment.

## Issues Encountered

- **Reel animation iteration**: Initial blur approach felt weak. Symbol cycling via DispatchQueue caused infinite flickering (stale closure capture). Task-based cycling looked amateurish. Final TimelineView approach delivers professional result.
- **SF Symbol visibility**: Original symbols (circle.fill, diamond.fill) looked too similar at small sizes. Changed to more distinct set.
- **Bundle ID rejection**: Apple rejects "com.example.*" prefix for device installation.

All issues resolved during execution.

## Self-Check: PASSED

**Files exist:**
```
✅ CasinoGame/CasinoGame/Features/Lobby/Views/LobbyView.swift
✅ CasinoGame/CasinoGame/Features/SlotGame/Views/ReelView.swift
✅ CasinoGame/CasinoGame/Features/SlotGame/Views/SlotGameView.swift
✅ CasinoGame/CasinoGame/Features/Shared/Utilities/SoundManager.swift
```

**Build verification:**
```
✅ xcodebuild → BUILD SUCCEEDED
```

**User checkpoint:**
```
✅ Approved — lobby, navigation, bet controls, win effects, audio, symbols all confirmed working
✅ Professional reel animation approved
```
