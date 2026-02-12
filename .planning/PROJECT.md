# Casino Game iOS

## What This Is

Social casino simulator inspired by Total Casino aesthetics — a collection of 7-8 slot machine games with different themes, grid sizes, and multipliers. Pure SwiftUI app for iOS 17+ with no external assets (SF Symbols only), designed to feel like a premium casino experience. Single-player, virtual currency only.

## Core Value

The app must deliver a satisfying, polished slot machine experience — smooth spinning animations, rewarding win feedback (haptics, visuals, sound), and a compelling lobby that makes players want to try every machine.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Lobby screen with grid of game cards (icon, name, description for each slot)
- [ ] 7-8 slot machine games with different themes and SF Symbol sets
- [ ] Multiple grid sizes across games (3x3, 5x3, 4x4)
- [ ] Spinning animation with random symbol cycling before landing
- [ ] Win detection on horizontal lines and diagonal lines
- [ ] Different multipliers per symbol based on rarity
- [ ] Starting balance of 10,000 virtual coins
- [ ] @AppStorage persistence for balance across sessions
- [ ] Adjustable bet system (change stake before each spin)
- [ ] Animated coin counter on wins
- [ ] Particle effects / visual highlighting on winning lines
- [ ] Daily bonus system (free coins each day)
- [ ] Rescue coins when balance hits zero
- [ ] Haptic feedback on spin, win, and bet changes
- [ ] Deep Navy (#001d3d) background, Gold/Orange gradient buttons, neon win accents
- [ ] Rounded containers with glass effect (Materials)
- [ ] Elegant typography
- [ ] Zero external assets — SF Symbols only

### Out of Scope

- Real money / in-app purchases — social casino only
- Multiplayer / online features — single-player experience
- Sound effects (audio files) — haptic feedback only, no bundled audio
- Backend / server — all local, @AppStorage
- Leaderboards / Game Center — not needed for v1

## Context

- Target: iOS 17+ (latest SwiftUI APIs available — scroll transitions, shader effects, etc.)
- Distribution: direct Xcode → iPhone, must compile and run with zero errors
- Inspiration: Total Casino visual language — dark luxury feel, gold accents, neon highlights on wins
- All symbols from SF Symbols library (crown.fill, diamond.fill, star.fill, heart.fill, bolt.fill, etc.)
- Full Xcode project with clean file separation (not single-file)

## Constraints

- **No external assets**: Everything built from SF Symbols + SwiftUI drawing — no image files, no custom fonts
- **Single file target**: One Xcode project, no packages/SPM dependencies
- **iOS 17+**: Can use latest SwiftUI features (ScrollTransition, phaseAnimator, etc.)
- **Zero errors on build**: Must compile and run immediately after project creation
- **Performance**: No lag on iPhone — smooth 60fps animations

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| SF Symbols only | Zero external assets requirement, instant setup | — Pending |
| @AppStorage for persistence | Simplest local storage, no CoreData overhead | — Pending |
| SwiftUI-only (no UIKit) | Modern, declarative, fits iOS 17+ target | — Pending |
| Multiple grid sizes | Variety across games (3x3, 5x3, 4x4) | — Pending |
| Haptic-only feedback | No audio files to bundle, still tactile | — Pending |

---
*Last updated: 2026-02-12 after initialization*
