---
phase: 02-complete-game-roster
plan: 02
subsystem: views-vfx
tags: [ui, animations, particles, paylines, lobby, celebration, quick-spin]
dependency_graph:
  requires: [02-01]
  provides: [8-game-lobby, neon-paylines, particle-celebrations, wild-scatter-badges, quick-spin-ui]
  affects: [user-experience, visual-polish]
tech_stack:
  added: [Canvas-particle-system, PaylineOverlayView, WinCelebrationView]
  patterns: [canvas-physics-simulation, neon-glow-composition, badge-overlay]
key_files:
  created:
    - CasinoGame/CasinoGame/Features/SlotGame/Views/WinCelebrationView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/PaylineOverlayView.swift
  modified:
    - CasinoGame/CasinoGame/Features/SlotGame/Views/GameCardView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/ReelView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/ReelGridView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/SlotGameView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/SymbolView.swift
    - CasinoGame/CasinoGame/Features/SlotGame/Views/BetControlView.swift
    - CasinoGame/CasinoGame.xcodeproj/project.pbxproj
decisions:
  - title: Canvas + Timer for particle physics
    rationale: Native SwiftUI Canvas avoids external SPM dependencies (no Vortex) — manual gravity simulation at 60fps gives full control over particle behavior
    impact: WinCelebrationView uses Timer.scheduledTimer for physics updates, Canvas for rendering
  - title: Neon glow via 3-layer blur/shadow composition
    rationale: SwiftUI doesn't have built-in neon effect — stacking blur layers with decreasing opacity creates convincing glow without custom shaders
    impact: PaylineOverlayView draws each winning payline with 3 overlapping strokes at different widths and opacities
  - title: SF Symbol suit.club.fill for clover
    rationale: clover.fill does not exist in SF Symbols — suit.club.fill is the closest available alternative and universally available
    impact: Lucky Sevens and Retro Slots symbol sets use suit.club.fill instead of clover.fill
metrics:
  tasks_completed: 2
  commits: 4
  files_created: 2
  files_modified: 7
  build_errors_fixed: 2 (invalid SF Symbol, unused variable warning)
  completed_date: 2026-02-12
  checkpoint: approved
---

# Phase 02 Plan 02: Views + VFX Summary

Updated all views and added visual effects for 8 unique slot machines with particle celebrations, neon payline highlights, Wild/Scatter badges, and Quick Spin toggle.

## What Was Built

### Task 1: 8-Game Lobby & Variable Grid UI

**GameCardView.swift:**
- Per-game accent colors from GameInfo.accentColor
- Grid size badge (e.g. "5x3", "3x3", "4x4")
- Payline count badge showing number of active paylines

**ReelView.swift:**
- Added quickSpin, rowCount, symbolSet parameters
- Dynamic symbol sizing: 50pt for 3-row grids, 40pt for 4-row grids
- Game-specific symbol generation using symbolSet

**ReelGridView.swift:**
- Passes quickSpin, rowCount, symbolSet through to ReelView
- Adjusted stagger delay for Quick Spin mode

**SlotGameView.swift:**
- Quick Spin toggle (bolt icon) in toolbar area
- Tier-specific win amount display with color coding
- Overlay layers for celebration and payline effects
- Scatter detection feedback

**BetControlView.swift:**
- HapticManager.shared.betChange() on bet adjustment

**Commit:** `32e5745`

---

### Task 2: Particle Effects, Neon Paylines, Win Celebrations

**WinCelebrationView.swift (NEW):**
- Custom Canvas particle system with gravity physics (800pt/s² acceleration)
- Tier-scaled particle count: 30 (small) → 60 (big) → 100 (mega) → 150 (jackpot)
- Particles spawn from top 20% of screen, fall with gravity, fade in last 30% of duration
- Tier display text with gold LinearGradient and double shadow glow
- Spring animation for text entry, ease-out for text fade
- Jackpot double-burst: second golden particle wave at 0.5s delay
- Auto-dismiss after tier.celebrationDuration

**PaylineOverlayView.swift (NEW):**
- Neon glow effect: 3 overlapping stroke layers (6pt/3pt/1.5pt width, 0.3/0.5/0.8 opacity)
- Animated path reveal using trim modifier
- Extracts payline patterns from winning positions to draw connecting lines
- Gold color matching Theme.gold

**SymbolView.swift:**
- Added configurable symbolSize parameter
- Wild badge: yellow "W" circle overlay at top-right
- Scatter badge: cyan sparkle circle overlay at top-right
- Win pulse animation with scale effect and glow shadows

**Commits:** `da4ae66`, `ea0c14f` (SF Symbol fix), `376c6fb` (warning fix)

---

## Deviations from Plan

### Auto-fixed Issues

**1. Invalid SF Symbol `clover.fill`**
- **Found during:** Human checkpoint — user reported empty icons on most games
- **Issue:** `clover.fill` doesn't exist in SF Symbols, causing invisible/empty symbol slots
- **Fix:** Replaced with `suit.club.fill` in Lucky Sevens and Retro Slots GameSymbolSets
- **Commit:** `ea0c14f`

**2. Unused variable warning in WinCelebrationView**
- **Found during:** Human checkpoint — user saw Xcode warning
- **Issue:** `let center = CGPoint(x: particle.x, y: particle.y)` was never used
- **Fix:** Removed the unused line
- **Commit:** `376c6fb`

---

## Checkpoint Result

**Status:** APPROVED
**User feedback:** Icons now display correctly on all games, Xcode warning resolved.

---

## Self-Check: PASSED

**Created files exist:**
- WinCelebrationView.swift
- PaylineOverlayView.swift

**Commits:** `32e5745`, `da4ae66`, `ea0c14f`, `376c6fb`

**Build:** Succeeded with zero errors, zero warnings.
