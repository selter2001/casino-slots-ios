# Phase 3: Economy & Retention - Research

**Researched:** 2026-02-13
**Domain:** SwiftUI state management with time-based retention mechanics
**Confidence:** HIGH

## Summary

Phase 3 implements virtual economy retention features (daily bonuses, streak rewards, rescue coins) using SwiftUI's native state management tools. The existing codebase already uses `@Observable` (iOS 17+) and `UserDefaults` for persistence via `CoinBalance`, establishing proven patterns to extend.

The core challenge is time-based logic: tracking 24-hour bonus eligibility, consecutive login streaks (3/7/14 days), and zero-balance rescue triggers. Swift's `Calendar` API provides robust date comparison methods (`isDate(_:inSameDayAs:)`, `isDateInToday()`) that handle time zones and daylight saving transitions automatically. For persistence, `@AppStorage` doesn't natively support `Date`, but extending `Date` with `RawRepresentable` (using `timeIntervalSinceReferenceDate` as `Double`) enables seamless integration.

Streak mechanics require minimal state: current streak count and last login timestamp. Industry best practices show progressive multipliers (2x/3x/5x at day thresholds) create "loyalty momentum" that significantly boosts retention—nearly 50% of top-100 iOS games use progression elements in daily rewards versus under 33% of non-top-grossing titles.

**Primary recommendation:** Extend existing `CoinBalance` @Observable class with daily bonus and rescue logic; create separate `StreakManager` @Observable class for login streak tracking; use protocol-based dependency injection for date providers to enable unit testing of time-sensitive logic.

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Foundation | iOS 17.0+ | `Calendar`, `Date`, `UserDefaults` | Apple's native date/time APIs handle time zones, DST, and calendar boundaries automatically |
| SwiftUI | iOS 17.0+ | `@Observable`, `@AppStorage`, `Timer` | iOS 17's Observation framework eliminates `@Published` boilerplate and improves view update efficiency |
| Swift | 5.9+ | `@Observable` macro | Required for iOS 17's Observation framework |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Combine | iOS 17.0+ | `Timer.publish()` | Countdown timer UI updates (alternative to `Timer` in SwiftUI) |
| XCTest | Built-in | Unit testing date logic | Test time-based conditions with injected date providers |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `@Observable` | `ObservableObject` + `@Published` | Legacy pattern; more boilerplate, less efficient view updates (updates on any property change vs. only observed properties) |
| `UserDefaults` | CoreData | Overkill for simple key-value persistence; adds complexity for 4 simple values (last bonus date, streak count, last streak date, rescue claimed) |
| `Calendar.isDate(_:inSameDayAs:)` | Manual 24-hour math | Breaks with DST transitions; time zone errors; calendar-day boundary is correct UX (00:01 after midnight = new day) |
| `Date` extension with `RawRepresentable` | Store `TimeInterval` as `Double` directly | Works, but loses type safety; raw `Double` values prone to misuse/misinterpretation |

**Installation:**
```bash
# No external dependencies — everything is built-in to iOS 17.0+
```

## Architecture Patterns

### Recommended Project Structure

```
Features/
├── Shared/
│   ├── Models/
│   │   ├── CoinBalance.swift           # Extend with daily bonus + rescue
│   │   ├── StreakManager.swift         # NEW: Login streak tracking
│   │   └── DateProviderProtocol.swift  # NEW: For testable time logic
│   ├── Utilities/
│   │   └── SystemDateProvider.swift    # NEW: Production date provider
│   └── Views/
│       ├── DailyBonusView.swift        # NEW: Claim UI
│       └── StreakProgressView.swift    # NEW: Streak display in lobby
└── Lobby/
    └── Views/
        └── LobbyView.swift              # Add streak progress UI
```

### Pattern 1: Date Storage with RawRepresentable

**What:** Extend `Date` to conform to `RawRepresentable` using `timeIntervalSinceReferenceDate` as raw value
**When to use:** Storing dates in `@AppStorage` or `UserDefaults` with type safety
**Example:**

```swift
// Source: https://fatbobman.com/en/posts/appstorage/
// Adapted for timeIntervalSinceReferenceDate (more efficient than JSON)
extension Date: RawRepresentable {
    public typealias RawValue = Double

    public init?(rawValue: RawValue) {
        self = Date(timeIntervalSinceReferenceDate: rawValue)
    }

    public var rawValue: RawValue {
        self.timeIntervalSinceReferenceDate
    }
}
```

### Pattern 2: Calendar Day Comparison

**What:** Use `Calendar.current.isDate(_:inSameDayAs:)` for same-day checks
**When to use:** Determining if bonus already claimed today, or if streak continues
**Example:**

```swift
// Source: Apple Developer Documentation
// https://developer.apple.com/documentation/foundation/calendar/2292885-isdate
func hasClaimedBonusToday(lastClaimDate: Date?) -> Bool {
    guard let lastClaim = lastClaimDate else { return false }
    return Calendar.current.isDateInToday(lastClaim)
}

func doesStreakContinue(lastLoginDate: Date?, currentDate: Date) -> Bool {
    guard let lastLogin = lastLoginDate else { return false }

    // Check if dates are consecutive calendar days
    if Calendar.current.isDate(lastLogin, inSameDayAs: currentDate) {
        return true // Same day
    }

    let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
    return Calendar.current.isDate(lastLogin, inSameDayAs: yesterday)
}
```

### Pattern 3: Streak State Management

**What:** Minimal state model with `Codable` for persistence
**When to use:** Tracking consecutive login days with testable logic
**Example:**

```swift
// Source: https://blog.lukeroberts.co/posts/streak-system/
struct Streak: Codable {
    var length: Int = 0
    var lastDate: Date?
}

@Observable
class StreakManager {
    private let storageKey = "loginStreak"
    private var dateProvider: DateProviding

    private(set) var currentStreak: Int = 0
    private var lastLoginDate: Date?

    init(dateProvider: DateProviding = SystemDateProvider()) {
        self.dateProvider = dateProvider
        loadStreak()
    }

    func recordLogin() {
        let now = dateProvider.now()

        if let lastLogin = lastLoginDate {
            if Calendar.current.isDateInToday(lastLogin) {
                // Already logged in today — no change
                return
            }

            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
            if Calendar.current.isDate(lastLogin, inSameDayAs: yesterday) {
                // Streak continues
                currentStreak += 1
            } else {
                // Streak broken — reset to 1
                currentStreak = 1
            }
        } else {
            // First login ever
            currentStreak = 1
        }

        lastLoginDate = now
        saveStreak()
    }

    private func loadStreak() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let streak = try? JSONDecoder().decode(Streak.self, from: data) else {
            return
        }
        currentStreak = streak.length
        lastLoginDate = streak.lastDate
    }

    private func saveStreak() {
        let streak = Streak(length: currentStreak, lastDate: lastLoginDate)
        if let data = try? JSONEncoder().encode(streak) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
```

### Pattern 4: Dependency Injection for Testable Time Logic

**What:** Protocol-based date provider to inject current time
**When to use:** Unit testing time-sensitive logic (streak calculation, bonus eligibility)
**Example:**

```swift
// Source: https://www.swiftbysundell.com/articles/time-traveling-in-swift-unit-tests/
protocol DateProviding {
    func now() -> Date
}

struct SystemDateProvider: DateProviding {
    func now() -> Date {
        Date()
    }
}

// For testing:
struct MockDateProvider: DateProviding {
    var currentDate: Date
    func now() -> Date { currentDate }
}

// Usage in tests:
func testStreakBreaksAfterTwoDays() {
    let mockDate = MockDateProvider(currentDate: Date())
    let manager = StreakManager(dateProvider: mockDate)

    manager.recordLogin() // Day 1
    mockDate.currentDate = Calendar.current.date(byAdding: .day, value: 2, to: mockDate.currentDate)!
    manager.recordLogin() // Day 3 (skipped day 2)

    XCTAssertEqual(manager.currentStreak, 1) // Reset to 1
}
```

### Pattern 5: Countdown Timer in SwiftUI

**What:** Use `Timer.publish()` or `@State` with `Task.sleep` for UI countdown
**When to use:** Displaying "Next bonus in: 4h 32m" countdown
**Example:**

```swift
// Source: https://www.hackingwithswift.com/quick-start/swiftui/how-to-use-a-timer-with-swiftui
struct CountdownView: View {
    let targetDate: Date
    @State private var timeRemaining: TimeInterval = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Text(formatTimeRemaining(timeRemaining))
            .onReceive(timer) { _ in
                updateTimeRemaining()
            }
            .onAppear {
                updateTimeRemaining()
            }
    }

    private func updateTimeRemaining() {
        timeRemaining = max(0, targetDate.timeIntervalSinceNow)
    }

    private func formatTimeRemaining(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        return String(format: "%dh %02dm", hours, minutes)
    }
}
```

### Pattern 6: Extending CoinBalance for Daily Bonus

**What:** Add daily bonus logic to existing `CoinBalance` @Observable class
**When to use:** Claiming daily bonus and tracking last claim date
**Example:**

```swift
@Observable
class CoinBalance {
    var coins: Int {
        didSet { save() }
    }

    private var lastDailyBonusDate: Date? {
        didSet { saveBonusDate() }
    }

    private let storageKey = "coinBalance"
    private let bonusDateKey = "lastDailyBonusDate"
    private let dailyBonusAmount = 500

    init() {
        let storedBalance = UserDefaults.standard.integer(forKey: storageKey)
        self.coins = storedBalance > 0 ? storedBalance : 10_000

        if let timestamp = UserDefaults.standard.object(forKey: bonusDateKey) as? Double {
            self.lastDailyBonusDate = Date(timeIntervalSinceReferenceDate: timestamp)
        }
    }

    func canClaimDailyBonus() -> Bool {
        guard let lastClaim = lastDailyBonusDate else {
            return true // Never claimed
        }
        return !Calendar.current.isDateInToday(lastClaim)
    }

    func claimDailyBonus() -> Int? {
        guard canClaimDailyBonus() else { return nil }

        coins += dailyBonusAmount
        lastDailyBonusDate = Date()
        return dailyBonusAmount
    }

    private func saveBonusDate() {
        if let date = lastDailyBonusDate {
            UserDefaults.standard.set(date.timeIntervalSinceReferenceDate, forKey: bonusDateKey)
        }
    }

    // Existing methods: canAfford, placeBet, addWinnings, save
}
```

### Pattern 7: Rescue Coins Trigger

**What:** Automatic coin grant when balance hits zero
**When to use:** Preventing game-over state, maintaining engagement
**Example:**

```swift
@Observable
class CoinBalance {
    private let rescueAmount = 250
    private let rescueCooldownKey = "lastRescueDate"
    private var lastRescueDate: Date?

    func checkAndTriggerRescue() -> Int? {
        guard coins == 0 else { return nil }

        // Optional: Add cooldown to prevent abuse
        if let lastRescue = lastRescueDate,
           Calendar.current.isDateInToday(lastRescue) {
            return nil // Already rescued today
        }

        coins += rescueAmount
        lastRescueDate = Date()
        UserDefaults.standard.set(lastRescueDate?.timeIntervalSinceReferenceDate, forKey: rescueCooldownKey)

        return rescueAmount
    }
}

// Call in SlotGameView or after bet placement:
// if let rescued = balance.checkAndTriggerRescue() {
//     // Show rescue notification
// }
```

### Anti-Patterns to Avoid

- **Manual 24-hour calculations:** Don't use `Date().addingTimeInterval(86400)` for "next day" logic—breaks with DST and ignores calendar day boundaries. Use `Calendar.current.date(byAdding: .day, value: 1)` instead.
- **Storing raw TimeInterval without context:** Saving bare `Double` values loses type safety; wrap in `Date` or use `RawRepresentable` extension.
- **Calling Date() directly in business logic:** Makes unit testing impossible; inject `DateProviding` protocol instead.
- **Updating streak on every app launch:** Only update on user action (e.g., claiming bonus) or explicit "check-in" to prevent background launches from counting.
- **No cooldown on rescue coins:** Without limits, users can drain/refill repeatedly for exploit potential.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Date comparison across time zones | Custom date math with `timeIntervalSince` | `Calendar.isDate(_:inSameDayAs:)` | Handles DST transitions, leap seconds, time zone offsets automatically |
| Countdown timer logic | Manual `DispatchSourceTimer` or `RunLoop` | `Timer.publish()` or SwiftUI `TimelineView` | SwiftUI integration, automatic cleanup, simpler API |
| Streak breaking detection | Custom day-diff calculation | `Calendar.dateComponents([.day], from:to:)` | Accounts for month/year boundaries, variable month lengths |
| Persistent state encoding | Manual plist or JSON writers | `Codable` + `UserDefaults` or `@AppStorage` | Type-safe, automatic encoding/decoding, compiler-checked |
| Time-based unit tests | `sleep()` or waiting for wall-clock time | Protocol-based `DateProviding` injection | Instant, deterministic tests; no flakiness from timing |

**Key insight:** Date/time logic has hidden complexity (time zones, DST, leap years, calendar systems). Always use Foundation's `Calendar` API—it handles edge cases battle-tested across billions of devices.

## Common Pitfalls

### Pitfall 1: Ignoring Time Zones in Date Comparisons

**What goes wrong:** `isDateInToday()` uses the device's current time zone. If user travels across time zones, "today" shifts, potentially allowing double-bonus claims or breaking streaks unexpectedly.

**Why it happens:** `Calendar.current` respects device time zone settings. Midnight in New York ≠ midnight in Tokyo.

**How to avoid:** For most single-player games, this is acceptable UX (user's local time is intuitive). If server-synced time is required, store dates in UTC and convert to local for display only.

**Warning signs:** QA reports "claimed bonus twice in one day" after simulating time zone changes in device settings.

### Pitfall 2: Not Handling Broken Streaks Gracefully

**What goes wrong:** User misses a day, loses a 13-day streak, feels punished, churns.

**Why it happens:** All-or-nothing streak resets create loss aversion and frustration.

**How to avoid:** Consider "streak shields" (one free skip) or "recovery windows" (3-hour grace period into next day). Alternatively, keep high-water mark visible ("Best streak: 13 days") to preserve sense of achievement.

**Warning signs:** Analytics show spike in churn on days immediately after streak breaks.

### Pitfall 3: Forgetting UserDefaults Isn't Instant

**What goes wrong:** App crashes before `UserDefaults.standard.set()` persists to disk, losing streak/bonus state.

**Why it happens:** UserDefaults writes asynchronously when "it deems appropriate" (Apple docs). Not guaranteed to be immediate.

**How to avoid:** For critical state, call `UserDefaults.standard.synchronize()` (deprecated but forces write) or accept rare loss as acceptable risk. For 100% reliability, use file-based persistence with explicit write-to-disk.

**Warning signs:** User reports "lost my streak after app crashed" in reviews.

### Pitfall 4: Testing Only Happy Path for Dates

**What goes wrong:** Streak logic works for normal cases but breaks on month boundaries, leap years, DST transitions.

**Why it happens:** Developers test "login today, login tomorrow" but not "login Jan 31, login Feb 1" or "login at 1:59 AM during DST spring-forward."

**How to avoid:** Write unit tests with edge-case dates:
- Month boundaries (Jan 31 → Feb 1)
- Year boundaries (Dec 31 → Jan 1)
- DST transitions (spring-forward/fall-back hours)
- Leap year Feb 28 → Feb 29

**Warning signs:** Bug reports spike on DST change dates or month-end dates.

### Pitfall 5: Exposing Exploit via Rescue Coins

**What goes wrong:** User intentionally loses all coins, claims rescue, repeats for infinite free coins.

**Why it happens:** No cooldown or limit on rescue coin grants.

**How to avoid:** Add daily cooldown (`isDateInToday(lastRescueDate)`) or lifetime limit (e.g., "3 rescues total"). Show UI warning: "Last rescue for today."

**Warning signs:** Analytics show abnormal spike in zero-balance events per user.

### Pitfall 6: @AppStorage with Date Before Extending with RawRepresentable

**What goes wrong:** Compiler error: "Date does not conform to RawRepresentable"

**Why it happens:** `@AppStorage` requires `RawRepresentable` conformance; `Date` doesn't have it by default.

**How to avoid:** Add `Date` extension with `RawRepresentable` (Pattern 1 above) in shared utilities file, imported project-wide.

**Warning signs:** Build fails immediately when adding `@AppStorage var lastBonus: Date?`

## Code Examples

Verified patterns from official sources:

### Calculating Next Midnight for Bonus Countdown

```swift
// Source: Apple Developer Documentation - Calendar
func nextMidnight() -> Date {
    let now = Date()
    let calendar = Calendar.current
    let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
    let startOfTomorrow = calendar.startOfDay(for: tomorrow)
    return startOfTomorrow
}

// Usage:
let nextBonusTime = nextMidnight()
let timeUntilBonus = nextBonusTime.timeIntervalSinceNow
// Display countdown: "Next bonus in: 4h 32m"
```

### Determining Streak Multiplier Based on Day Count

```swift
// Source: Industry best practices from GameRefinery research
func streakMultiplier(for streakDays: Int) -> Double {
    switch streakDays {
    case 3..<7:
        return 2.0 // 2x multiplier at day 3
    case 7..<14:
        return 3.0 // 3x multiplier at day 7
    case 14...:
        return 5.0 // 5x multiplier at day 14+
    default:
        return 1.0 // Base rate (days 1-2)
    }
}

// Apply to daily bonus:
let baseBonus = 500
let multiplier = streakMultiplier(for: streakManager.currentStreak)
let bonusAmount = Int(Double(baseBonus) * multiplier)
```

### Complete Integrated Example: DailyBonusView

```swift
struct DailyBonusView: View {
    @Bindable var balance: CoinBalance
    @Bindable var streakManager: StreakManager
    @State private var showCelebration = false

    var body: some View {
        VStack(spacing: 16) {
            if balance.canClaimDailyBonus() {
                Button {
                    claimBonus()
                } label: {
                    VStack {
                        Image(systemName: "gift.fill")
                            .font(.system(size: 48))
                        Text("Claim Daily Bonus")
                            .font(Theme.titleFont)
                        Text("+\(bonusAmount) coins")
                            .font(Theme.balanceFont)
                    }
                    .padding()
                    .background(Theme.buttonGradient)
                    .cornerRadius(Theme.cornerRadius)
                }
            } else {
                VStack {
                    Text("Next bonus in:")
                    CountdownView(targetDate: nextMidnight())
                        .font(Theme.balanceFont)
                }
            }

            StreakProgressView(currentStreak: streakManager.currentStreak)
        }
        .overlay {
            if showCelebration {
                WinCelebrationView(amount: bonusAmount, tier: .big)
            }
        }
    }

    private var bonusAmount: Int {
        let base = 500
        let multiplier = streakMultiplier(for: streakManager.currentStreak)
        return Int(Double(base) * multiplier)
    }

    private func claimBonus() {
        if let claimed = balance.claimDailyBonus() {
            streakManager.recordLogin()
            HapticManager.shared.trigger(.success)
            SoundManager.shared.playWin(tier: .big)
            showCelebration = true

            Task {
                try? await Task.sleep(for: .seconds(2))
                showCelebration = false
            }
        }
    }

    private func nextMidnight() -> Date {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        return Calendar.current.startOfDay(for: tomorrow)
    }

    private func streakMultiplier(for days: Int) -> Double {
        switch days {
        case 3..<7: return 2.0
        case 7..<14: return 3.0
        case 14...: return 5.0
        default: return 1.0
        }
    }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `ObservableObject` + `@Published` | `@Observable` macro | iOS 17 (2023) | Eliminates boilerplate, improves performance (only updates views observing changed properties) |
| `@AppStorage` with `String` dates | `RawRepresentable` extension for `Date` | Community pattern (2020+) | Type safety, compile-time checks, cleaner API |
| 24-hour math with `TimeInterval` | `Calendar` day boundaries | Long-standing best practice | Correct UX (midnight = new day), handles DST/time zones |
| Manual JSON encoding to UserDefaults | `Codable` structs | Swift 4+ (2017) | Automatic serialization, compiler-enforced schema |
| `Timer` in UIKit | `Timer.publish()` or `TimelineView` | SwiftUI evolution (2019+) | Better SwiftUI integration, automatic cleanup on view disappearance |

**Deprecated/outdated:**
- `UserDefaults.standard.synchronize()`: Apple docs say it's "unnecessary and shouldn't be used," but some developers still use it for critical writes despite deprecation.
- Manual `DateFormatter` for day comparisons: Replaced by `Calendar.isDate(_:inSameDayAs:)` which is simpler and more reliable.

## Open Questions

1. **Should streak breaking be forgiving or strict?**
   - What we know: Industry uses both models. Strict resets (lose all progress) create urgency; forgiving systems (grace periods, shields) reduce frustration.
   - What's unclear: User testing required to determine which fits this casino game's tone (casual fun vs. high-stakes engagement).
   - Recommendation: Start strict (reset to 1), add analytics to track day-after-break churn. If >20% churn spike, consider adding one "streak shield" at 7-day milestone.

2. **Should rescue coins have a cooldown or lifetime limit?**
   - What we know: Unlimited rescue = exploit potential. Too restrictive = frustration.
   - What's unclear: Optimal balance between safety net and game economy.
   - Recommendation: Daily cooldown (one rescue per 24 hours) prevents exploitation while still providing safety net. Monitor analytics for abuse patterns.

3. **Should daily bonus reset at midnight local time or fixed UTC time?**
   - What we know: Local midnight is intuitive UX. UTC midnight enables server-side enforcement but confuses users in different time zones.
   - What's unclear: Whether time-zone exploitation (VPN to claim twice) is a concern for local-only game.
   - Recommendation: Use local midnight (`Calendar.current`) for simplicity. No server = no need for UTC enforcement.

4. **Should streak multipliers stack with base bonus or replace it?**
   - What we know: Stacking (500 base × 2x = 1000) vs. fixed tiers (500/1000/1500/2500).
   - What's unclear: Which feels more rewarding to players; which is easier to balance economically.
   - Recommendation: Use stacking multipliers (clearer progression), cap at 5x to prevent runaway inflation.

## Sources

### Primary (HIGH confidence)

- Apple Developer Documentation - Calendar.isDate(_:inSameDayAs:): https://developer.apple.com/documentation/foundation/calendar/2292885-isdate
- Apple Developer Documentation - @AppStorage: https://developer.apple.com/documentation/swiftui/appstorage
- fatbobman.com - Mastering @AppStorage in SwiftUI: https://fatbobman.com/en/posts/appstorage/
- fatbobman.com - Extending @AppStorage for Arrays/Dates/Custom Types: https://fatbobman.com/en/snippet/extending-supported-data-types-for-appstorage/
- Luke Roberts Blog - Designing and Implementing a Daily Streak System in Swift: https://blog.lukeroberts.co/posts/streak-system/

### Secondary (MEDIUM confidence)

- HackingWithSwift - What is @AppStorage: https://www.hackingwithswift.com/quick-start/swiftui/what-is-the-appstorage-property-wrapper
- HackingWithSwift - How to use Timer with SwiftUI: https://www.hackingwithswift.com/quick-start/swiftui/how-to-use-a-timer-with-swiftui
- Medium (@setsailswift) - Daily Countdown Timer in SwiftUI: https://medium.com/@setsailswift/daily-countdown-timer-in-swiftui-7b2e8c594640
- Donny Wals - @Observable in SwiftUI explained: https://www.donnywals.com/observable-in-swiftui-explained/
- nilcoalescing.com - Using @Observable in SwiftUI: https://nilcoalescing.com/blog/ObservableInSwiftUI/
- Swift by Sundell - Time traveling in Swift unit tests: https://www.swiftbysundell.com/articles/time-traveling-in-swift-unit-tests/
- Essential Developer - Testing Date Span in Swift: https://www.essentialdeveloper.com/articles/testing-date-span-in-swift-controlling-the-current-date-and-time-ios-lead-essentials-community-qa/

### Industry Research (MEDIUM confidence)

- GameRefinery - Feature Spotlight: Progression Elements in Daily Rewards: https://www.gamerefinery.com/feature-spotlight-progression-daily-rewards/
- Beamable - Inspiring Examples of Daily Login Rewards: https://beamable.com/blog/inspiring-examples-of-daily-login-rewards-for-your-mobile-game
- Adapty - Mobile Game Monetization Strategies 2026: https://adapty.io/blog/mobile-game-monetization/
- OpenForge - Mobile Game Monetization Strategies to Retain Players: https://openforge.io/mobile-game-monetization-strategies-2026/
- Keewano - 7 Reward Systems to Hook Mobile Gamers: https://keewano.com/blog/reward-systems-mobile-games/

### Tertiary (LOW confidence - community patterns)

- Apple Developer Forums - @AppStorage with Date in SwiftUI: https://developer.apple.com/forums/thread/687835
- Medium (various) - SwiftUI @Observable best practices articles

## Metadata

**Confidence breakdown:**
- Standard stack: **HIGH** - All built-in iOS 17 APIs, verified in Apple docs and existing codebase patterns
- Architecture: **HIGH** - Patterns verified in authoritative sources (Apple, Swift by Sundell, fatbobman); existing codebase already uses @Observable + UserDefaults
- Pitfalls: **MEDIUM-HIGH** - Date/time edge cases well-documented; rescue coin exploit and streak UX questions require testing
- Industry practices (multipliers, day thresholds): **MEDIUM** - GameRefinery and Beamable sources credible but not primary research; specific thresholds (3/7/14) from requirements, not empirically validated

**Research date:** 2026-02-13
**Valid until:** ~60 days (March 2026) — SwiftUI patterns stable; iOS 17 baseline established; retention mechanics slow-moving domain
