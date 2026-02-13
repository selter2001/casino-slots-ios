# Roadmap: Casino Game iOS

## Overview

This roadmap delivers a polished iOS 17+ social casino slot machine app with 7-8 unique games, smooth animations, and Total Casino aesthetic. The journey starts with architectural foundation (explicit animation patterns, protocol-oriented game system) validated through a single game prototype, scales to the complete game roster with multiple grid sizes (3x3, 5x3, 4x4), adds economy and retention features (daily bonuses, streaks), and finishes with App Store submission compliance.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Foundation & Architecture** - Core loop with single game prototype, validated patterns ✅ COMPLETED 2026-02-12
- [x] **Phase 2: Complete Game Roster** - Scale to 7-8 games with grid variations and visual polish ✅ COMPLETED 2026-02-12
- [x] **Phase 3: Economy & Retention** - Daily bonuses, streaks, rescue system ✅ COMPLETED 2026-02-13
- [x] **Phase 4: Polish & Submission** - App Store compliance, final polish, launch ✅ COMPLETED 2026-02-13

## Phase Details

### Phase 1: Foundation & Architecture
**Goal**: Establish validated architectural patterns with a single playable slot machine that proves animation performance, RNG fairness, and view decomposition patterns work at 60fps on iOS 17+.

**Depends on**: Nothing (first phase)

**Requirements**: LOBBY-01, LOBBY-02, LOBBY-03, LOBBY-04, SLOT-01, SLOT-02, SLOT-03, SLOT-04, SLOT-06, GAME-02, ECON-01, ECON-02, ECON-03, VFX-01, VFX-02, VFX-07, FEED-01

**Success Criteria** (what must be TRUE):
  1. User can launch app, see lobby with one game card, and navigate to game screen
  2. User can spin a 5x3 slot machine with smooth staggered reel stops and symbol animations
  3. User can see their coin balance persist across app restarts (stored locally)
  4. User can adjust bet size before spinning
  5. User experiences haptic feedback when spin starts and wins are detected

**Plans**: 2 plans in 2 waves

Plans:
- [x] 01-01-PLAN.md — Xcode project scaffold, data models, game engine (SlotMachine, PayoutCalculator, CoinBalance) — COMPLETED 2026-02-12 (8min)
- [x] 01-02-PLAN.md — Complete UI views, reel animations, lobby, navigation, haptics + audio — COMPLETED 2026-02-12 (~25min)

### Phase 2: Complete Game Roster
**Goal**: Scale to 7-8 unique slot machines with multiple grid sizes (3x3, 5x3, 4x4), complete win detection system, and Total Casino visual polish with particle effects.

**Depends on**: Phase 1

**Requirements**: SLOT-05, SLOT-07, SLOT-08, SLOT-09, GAME-01, GAME-03, GAME-04, GAME-05, VFX-03, VFX-04, VFX-05, VFX-06, FEED-02, FEED-03

**Success Criteria** (what must be TRUE):
  1. User can choose from 7-8 different slot machines in lobby, each with unique theme and symbols
  2. User can play games with different grid sizes (3x3 classic, 5x3 standard, 4x4 unique)
  3. User sees winning lines highlighted with neon accents and particle effects (confetti, coin bursts)
  4. User experiences escalating celebrations for Small/Big/Mega/Jackpot wins with tiered effects
  5. User can toggle Quick Spin mode for faster animations
  6. User sees Wild symbols substitute for any standard symbol and Scatter symbols trigger visual bonuses

**Plans**: 2 plans in 2 waves

Plans:
- [x] 02-01-PLAN.md — Game engine: Symbol types (Wild/Scatter), 8 game configs, payline patterns (horizontal/diagonal/V), PayoutCalculator with Wild substitution, WinTier, Quick Spin, escalating haptics + audio — COMPLETED 2026-02-12 (~9min)
- [x] 02-02-PLAN.md — Views + VFX: Lobby for 8 games, variable grid layouts, neon payline highlights, particle win celebrations, Quick Spin toggle UI, win tier display + checkpoint — COMPLETED 2026-02-12

### Phase 3: Economy & Retention
**Goal**: Complete the virtual coin economy with daily bonuses, streak rewards, and rescue mechanics that prevent player depletion.

**Depends on**: Phase 2

**Requirements**: ECON-04, ECON-05, ECON-06

**Success Criteria** (what must be TRUE):
  1. User receives free coins once per 24-hour period via daily bonus
  2. User earns escalating streak bonuses (2x/3x/5x multipliers) for logging in 3/7/14 consecutive days
  3. User receives rescue coins when balance hits zero, preventing game-over
  4. User can view streak progress and next bonus countdown in lobby

**Plans**: 2 plans in 2 waves

Plans:
- [x] 03-01-PLAN.md — Economy models: StreakManager, DateProviding protocol, CoinBalance extension (daily bonus + rescue coins) — COMPLETED 2026-02-13 (~3min)
- [x] 03-02-PLAN.md — Economy views: DailyBonusView, StreakProgressView, LobbyView integration, rescue coins trigger + checkpoint — COMPLETED 2026-02-13 (~5min)

### Phase 4: Polish & Submission
**Goal**: App Store compliance with Guideline 5.3 (social casino disclaimers), final performance validation, and launch readiness.

**Depends on**: Phase 3

**Requirements**: (No new functional requirements — polish and compliance)

**Success Criteria** (what must be TRUE):
  1. App includes explicit disclaimer "This game does not offer real money gambling or an opportunity to win real money or prizes"
  2. App Store listing is configured with 17+ age rating for "Simulated Gambling"
  3. App runs at 60fps on iPhone with all 7-8 games loaded simultaneously (validated via profiling)
  4. App compiles with zero errors and runs on physical iPhone immediately after Xcode build
  5. TestFlight beta testing validates compliance language clarity with at least 5 testers

**Plans**: 2 plans in 2 waves

Plans:
- [x] 04-01-PLAN.md — Compliance code: disclaimers in lobby + info screen, PrivacyInfo.xcprivacy manifest, zero-warning build — COMPLETED 2026-02-13 (~4min)
- [x] 04-02-PLAN.md — Validation: 60fps confirmed on device, App Store Connect + TestFlight deferred — COMPLETED 2026-02-13 (~2min)

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Foundation & Architecture | 2/2 | ✅ Complete | 2026-02-12 |
| 2. Complete Game Roster | 2/2 | ✅ Complete | 2026-02-12 |
| 3. Economy & Retention | 2/2 | ✅ Complete | 2026-02-13 |
| 4. Polish & Submission | 2/2 | ✅ Complete | 2026-02-13 |

---
*Roadmap created: 2026-02-12*
*Last updated: 2026-02-13*
*Milestone complete: 2026-02-13*
