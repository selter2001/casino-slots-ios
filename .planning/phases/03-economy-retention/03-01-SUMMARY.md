---
phase: 03-economy-retention
plan: 01
subsystem: economy
tags: [daily-bonus, streak-tracking, rescue-coins, userdefaults, observable, retention]

# Dependency graph
requires:
  - phase: 01-foundation-architecture
    provides: CoinBalance with UserDefaults persistence pattern
provides:
  - DateProviding protocol for testable date injection
  - StreakManager for consecutive login tracking with 4-tier multiplier system
  - CoinBalance daily bonus claiming (500 base * streak multiplier)
  - Rescue coins system (250 coins when balance=0, daily cooldown)
  - UserDefaults persistence for all retention state
affects: [03-02-daily-bonus-ui, 04-polish-ux]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - DateProviding protocol for testable time-based logic
    - Codable struct persistence in UserDefaults
    - Calendar.isDateInToday for daily cooldown checks
    - Computed properties for UI-ready state (nextBonusDate, streakMultiplier, nextMilestone)

key-files:
  created:
    - CasinoGame/CasinoGame/Features/Shared/Models/DateProviding.swift
    - CasinoGame/CasinoGame/Features/Shared/Models/StreakManager.swift
  modified:
    - CasinoGame/CasinoGame/Features/Shared/Models/CoinBalance.swift

key-decisions:
  - "Streak multiplier thresholds: 1x (days 0-2), 2x (3-6), 3x (7-13), 5x (14+)"
  - "Daily bonus base amount: 500 coins (multiplied by streak)"
  - "Rescue coin amount: 250 coins (one-time per day when balance=0)"
  - "UserDefaults keys: loginStreak (Codable), lastDailyBonusDate (Double), lastRescueDate (Double)"
  - "Calendar.isDateInToday for daily cooldown checks (handles timezones)"

patterns-established:
  - "DateProviding protocol: Injectable date source for testable time logic"
  - "Streak persistence: Codable struct with JSONEncoder/Decoder in UserDefaults"
  - "Daily cooldowns: Calendar.isDateInToday comparison with last action date"
  - "Computed properties for UI: nextBonusDate, streakMultiplier, nextMilestone"

# Metrics
duration: 3min
completed: 2026-02-13
---

# Phase 03 Plan 01: Economy Data Models Summary

**Daily bonus (500 * streak multiplier), login streak tracking (1x/2x/3x/5x tiers), and rescue coins (250 when broke) with UserDefaults persistence**

## Performance

- **Duration:** 3m 13s
- **Started:** 2026-02-13T01:16:42Z
- **Completed:** 2026-02-13T01:19:55Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments

- DateProviding protocol enables future unit testing of time-dependent logic
- StreakManager tracks consecutive login days with 4-tier multiplier system (1x/2x/3x/5x)
- CoinBalance extended with daily bonus claiming (base 500 * streak multiplier, once per calendar day)
- Rescue coins grant 250 coins when balance hits zero (daily cooldown)
- All retention state persists across app restarts via UserDefaults

## Task Commits

Each task was committed atomically:

1. **Task 1: DateProviding protocol and StreakManager** - `7515f89` (feat)
2. **Task 2: Extend CoinBalance with daily bonus and rescue coins** - `4623f72` (feat)

## Files Created/Modified

- `CasinoGame/CasinoGame/Features/Shared/Models/DateProviding.swift` - Protocol for injectable date source (testability pattern), SystemDateProvider conformance
- `CasinoGame/CasinoGame/Features/Shared/Models/StreakManager.swift` - Login streak tracking with recordLogin(), consecutive day detection, multiplier calculation (1x/2x/3x/5x), nextMilestone for UI progress
- `CasinoGame/CasinoGame/Features/Shared/Models/CoinBalance.swift` - Extended with canClaimDailyBonus(), claimDailyBonus(streakMultiplier:), nextBonusDate, checkAndTriggerRescue(), UserDefaults persistence for bonus/rescue dates

## Decisions Made

- **Streak multiplier tiers:** 1x for days 0-2, 2x for 3-6, 3x for 7-13, 5x for 14+ (balanced progression with 3-day early milestone to build habit)
- **Daily bonus base amount:** 500 coins (modified by streak multiplier, provides meaningful progression)
- **Rescue coin amount:** 250 coins (half of base daily bonus, safety net without removing incentive to earn)
- **Persistence strategy:** UserDefaults with timeIntervalSinceReferenceDate for dates (simple, lightweight, sufficient for retention data)
- **Daily cooldown check:** Calendar.isDateInToday() instead of 24-hour timers (aligns with player expectation of "once per calendar day")

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

**Ready for Plan 02 (Daily Bonus UI):**
- CoinBalance has canClaimDailyBonus(), claimDailyBonus(streakMultiplier:) ready for UI binding
- StreakManager has currentStreak, streakMultiplier, nextMilestone for display
- nextBonusDate computed property ready for countdown timer
- All state persists correctly via UserDefaults

**No blockers.**

## Self-Check: PASSED

All claimed files and commits verified:
- FOUND: DateProviding.swift
- FOUND: StreakManager.swift
- FOUND: commit 7515f89 (Task 1)
- FOUND: commit 4623f72 (Task 2)

---
*Phase: 03-economy-retention*
*Completed: 2026-02-13*
