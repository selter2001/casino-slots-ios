# Casino Game iOS

## What This Is

Social casino simulator inspired by Total Casino aesthetics — 8 slot machine games with different themes, grid sizes (3x3, 5x3, 4x4), and multipliers. Pure SwiftUI app for iOS 17+ with zero external assets (SF Symbols only), featuring 60fps reel animations, particle win effects, daily bonuses, and App Store Guideline 5.3 compliance.

## Core Value

The app must deliver a satisfying, polished slot machine experience — smooth spinning animations, rewarding win feedback (haptics, visuals, sound), and a compelling lobby that makes players want to try every machine.

## Requirements

### Validated

- ✓ Lobby screen with grid of game cards (icon, name, description) — v1.0
- ✓ 8 slot machine games with unique themes and SF Symbol sets — v1.0
- ✓ Multiple grid sizes (3x3, 5x3, 4x4) — v1.0
- ✓ Spinning animation with staggered reel stops at 60fps — v1.0
- ✓ Win detection on horizontal and diagonal lines — v1.0
- ✓ Wild/Scatter symbol mechanics — v1.0
- ✓ Starting balance 10,000 coins with @AppStorage persistence — v1.0
- ✓ Adjustable bet system — v1.0
- ✓ Particle effects and neon highlights on winning lines — v1.0
- ✓ Daily bonus, streak multipliers, rescue coins — v1.0
- ✓ Haptic feedback on spin, win, and bet changes — v1.0
- ✓ Quick Spin mode — v1.0
- ✓ App Store Guideline 5.3 disclaimers and privacy manifest — v1.0
- ✓ 60fps on physical device — v1.0

### Active

(None — next milestone requirements TBD)

### Out of Scope

- Real money / in-app purchases — social casino only
- Multiplayer / online features — single-player experience
- Backend / server — all local, @AppStorage
- Leaderboards / Game Center — not needed for v1

## Context

**Current state:** v1.0 MVP shipped (2026-02-13). 2,651 lines of Swift across 68 files.

**Tech stack:** SwiftUI, iOS 17+, @Observable, TimelineView, Canvas, AVAudioEngine, SF Symbols.

**Architecture:** Feature-based folder structure (Shared/Lobby/SlotGame), protocol-oriented game engine (PaylinePattern protocol), strategy pattern for grid-specific paylines.

**Deferred items:** App Store Connect configuration (17+ age rating), TestFlight beta distribution. These are external service steps — no code changes required.

## Constraints

- **No external assets**: Everything built from SF Symbols + SwiftUI drawing — no image files, no custom fonts
- **Single file target**: One Xcode project, no packages/SPM dependencies
- **iOS 17+**: Uses latest SwiftUI features (@Observable, TimelineView, Canvas)
- **Zero errors on build**: Compiles and runs immediately
- **Performance**: 60fps validated on physical iPhone

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| SF Symbols only | Zero external assets requirement, instant setup | ✓ Good — 8 games with distinct visual identity |
| @AppStorage for persistence | Simplest local storage, no CoreData overhead | ✓ Good — sufficient for coins, streaks, settings |
| SwiftUI-only (no UIKit) | Modern, declarative, fits iOS 17+ target | ✓ Good — clean architecture, 60fps |
| Multiple grid sizes | Variety across games (3x3, 5x3, 4x4) | ✓ Good — distinct gameplay per machine |
| TimelineView for reels | Frame-accurate continuous scrolling | ✓ Good — 60fps with cubic ease-out |
| AVAudioEngine synthesized tones | No bundled audio files | ✓ Good — zero-asset audio feedback |
| Canvas for particles | No SPM dependency, full physics control | ✓ Good — tiered win celebrations work well |
| DateProviding protocol | Injectable date sources for testability | ✓ Good — streak logic testable |
| Lobby footer disclaimer | Meets Apple "prominent display" requirement | ✓ Good — always visible on scroll |

---
*Last updated: 2026-02-13 after v1.0 milestone*
