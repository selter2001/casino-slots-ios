# Phase 4: Polish & Submission - Research

**Researched:** 2026-02-13
**Domain:** iOS App Store compliance, performance profiling, and launch readiness
**Confidence:** HIGH

## Summary

Phase 4 focuses on three critical domains: (1) App Store Guideline 5.3 compliance for social casino apps requiring explicit "no real money" disclaimers and 17+ age rating, (2) performance validation using Xcode Instruments to guarantee 60fps with all games loaded, and (3) TestFlight beta testing to validate compliance language clarity with external testers.

The phase requires zero new functional features. Instead, it demands rigorous validation of existing implementation against App Store requirements, performance benchmarks, and real-world usability with beta testers. The primary risk is rejection due to unclear gambling disclaimers or misleading language—Apple enforces Guideline 5.3 strictly for gambling-related apps.

**Primary recommendation:** Add prominent disclaimer text in-app and App Store listing stating "This game does not offer real money gambling or an opportunity to win real money or prizes", configure 17+ age rating with "Simulated Gambling" content descriptor, profile with Instruments Time Profiler and SwiftUI instrument to validate 60fps across all scenarios, and conduct TestFlight testing with minimum 5 external testers to confirm compliance language is clear and unambiguous.

## Standard Stack

### Core Tools
| Tool | Version | Purpose | Why Standard |
|------|---------|---------|--------------|
| Xcode Instruments | 16+ | Performance profiling, leak detection | Apple's official profiling suite, required for release optimization |
| Time Profiler | Built-in | CPU sampling to identify slow code paths | Industry standard for identifying 60fps bottlenecks |
| SwiftUI Instrument | Built-in (iOS 17+) | Track SwiftUI view updates and rendering | Purpose-built for SwiftUI performance analysis |
| Memory Graph Debugger | Built-in | Detect retain cycles and memory leaks | Visual memory leak detection in Xcode |
| TestFlight | Built-in | Beta distribution and testing | Apple's official beta testing platform |
| App Store Connect | Web | Submission, metadata, age ratings | Required for all App Store submissions |

### Supporting Tools
| Tool | Version | Purpose | When to Use |
|------|---------|---------|-------------|
| Leaks Instrument | Built-in | Memory leak detection over time | When profiling for memory issues |
| Hangs and Hitches | Built-in | Responsiveness tracking | When diagnosing UI stutter or frame drops |
| drawingGroup() | SwiftUI | Metal-accelerated rendering | When Canvas rendering is slow (500+ particles) |

### No External Dependencies
This phase requires **zero** external packages. All tools are built into Xcode or part of Apple's developer ecosystem.

## Standard Stack - Compliance Requirements

### App Store Guideline 5.3
| Requirement | Implementation | Source |
|-------------|----------------|--------|
| Explicit disclaimer | "This game does not offer real money gambling or an opportunity to win real money or prizes" | [Shopapper](https://shopapper.com/fix-apple-gambling-app-rejection-guideline-5-3/), [Pulsz App Store](https://apps.apple.com/us/app/pulsz-online-casino-games/id1594248922) |
| Age gate | 17+ age rating | Apple enforced for simulated gambling |
| Content descriptor | "Simulated Gambling" - Frequent/Intense | [Apple Age Ratings](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) |
| No IAP for gambling | Cannot use in-app purchase for game currency tied to gambling mechanics | [App Store Guidelines 5.3.3](https://developer.apple.com/app-store/review/guidelines/) |

**CRITICAL:** As of January 31, 2026, developers must provide responses to updated age rating questions for each app. Apps with "Frequent/Intense Simulated Gambling" are automatically rated 17+ in all regions. Source: [Apple Developer News](https://developer.apple.com/news/?id=08192019a)

### SDK and Build Requirements (April 28, 2026)
| Requirement | Value | Deadline |
|-------------|-------|----------|
| iOS SDK | iOS 26 SDK or later | April 28, 2026 |
| Xcode Version | Xcode 16+ | April 28, 2026 |
| Architecture | 64-bit required | Already enforced |

Source: [Apple Upcoming Requirements](https://medium.com/@saianbusekar/xcode-26-becomes-mandatory-in-april-2026-requirements-submission-checklist-43a9a853105e)

**Note:** This project targets iOS 17.0+, which is compatible with the iOS 26 SDK requirement.

## Architecture Patterns

### Performance Profiling Workflow

**Standard approach for 60fps validation:**

```
1. Build for profiling: Product > Profile (Cmd+I)
   - Automatically uses Release configuration
   - Enables compiler optimizations (-O, whole-module-optimization)

2. Select SwiftUI template in Instruments
   - Includes: SwiftUI instrument, Time Profiler, Hangs & Hitches
   - Tracks: View body updates, representable updates, other updates

3. Execute stress test scenario
   - Load all 7-8 slot games simultaneously
   - Trigger particle effects across multiple games
   - Monitor for sustained 60fps (16ms per frame)

4. Analyze results
   - Orange/red highlights = slow updates (>16ms)
   - Expand SwiftUI track to identify specific view updates
   - Use Time Profiler to find CPU-intensive code paths
```

**Source:** [Apple WWDC25 - Optimize SwiftUI Performance](https://developer.apple.com/videos/play/wwdc2025/306/), [Hacking with Swift](https://www.hackingwithswift.com/quick-start/swiftui/how-to-use-instruments-to-profile-your-swiftui-code-and-identify-slow-layouts)

### TestFlight Beta Testing Pattern

**Recommended workflow:**

```
1. Internal Testing (Team Members)
   - Up to 100 internal testers from development team
   - No App Review required
   - Test core functionality and critical compliance elements

2. External Testing (Public Beta)
   - Up to 10,000 external testers
   - First build requires App Review approval for TestFlight
   - Focus: Validate disclaimer clarity with real users

3. Feedback Collection
   - Use TestFlight's built-in feedback mechanism
   - Monitor analytics for crash reports
   - Specific question: "Is the 'no real money' disclaimer clear?"

4. Iterate if needed
   - Update builds without re-review (unless significant changes)
   - Minimum 5 testers must confirm disclaimer clarity
```

**Source:** [Apple TestFlight Overview](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/), [Kodeco TestFlight Guide](https://www.kodeco.com/books/ios-app-distribution-best-practices/v1.0/chapters/6-testflight)

### Build Configuration Pattern

**Release vs. Debug optimization settings:**

| Setting | Debug | Release | Why |
|---------|-------|---------|-----|
| Optimization Level | None (-Onone) | Speed (-O) | Fast compile vs. fast runtime |
| Compilation Mode | Incremental | Whole Module | Parallel builds vs. cross-module optimization |
| Swift Compiler Assertions | Debug | Release | Keep runtime checks in release builds for safety |
| Whole Module Optimization | OFF | ON | Enable cross-file optimizations |

**Source:** [Swift Optimization Tips](https://github.com/swiftlang/swift/blob/main/docs/OptimizationTips.rst), [Use Your Loaf](https://useyourloaf.com/blog/swift-whole-module-optimization/)

## Architecture Patterns - SwiftUI Performance

### Pattern 1: Canvas with TimelineView for Particle Effects

**What:** Combine TimelineView (frame timing) with Canvas (GPU-accelerated drawing) for efficient particle rendering.

**When to use:** Any scenario with 100+ particles or 60fps animation requirements.

**Example:**
```swift
// Source: Medium - Advanced SwiftUI Rendering
// https://medium.com/@mrhotfix/advanced-swiftui-rendering-canvas-particle-effects-and-metal-shaders-1cd9fe6d79d9

TimelineView(.animation(minimumInterval: 1/60)) { context in
    Canvas { context, size in
        // Render all particles in single Canvas pass
        for particle in particles {
            context.draw(particle.image, at: particle.position)
        }
    }
}
```

**Critical optimization:** Use `minimumInterval: 1/60` to cap update rate at 60fps. Without it, `.animation` schedule updates "as fast as possible" which wastes CPU cycles.

**Source:** [Commit Studio - Advanced Animations](https://commitstudiogs.medium.com/advanced-animations-in-swiftui-using-timelineview-and-canvas-cf71fbcb2f11)

### Pattern 2: drawingGroup() for Complex SwiftUI Views

**What:** Force SwiftUI to render view hierarchy into off-screen Metal texture, bypassing per-view rendering overhead.

**When to use:** When standard SwiftUI rendering drops below 60fps (e.g., 500+ Circle() views in ForEach).

**Example:**
```swift
// Source: Hacking with Swift
// https://www.hackingwithswift.com/books/ios-swiftui/enabling-high-performance-metal-rendering-with-drawinggroup

ForEach(0..<500) { i in
    Circle()
        .fill(Color.random)
}
.drawingGroup() // Renders entire hierarchy to Metal texture
```

**Tradeoff:** Increases memory usage (off-screen buffer), but dramatically improves frame rate.

**Source:** [Hacking with Swift - Special Effects](https://www.hackingwithswift.com/articles/246/special-effects-with-swiftui)

### Pattern 3: @Observable Data Flow (iOS 17+)

**What:** SwiftUI tracks specific property reads within view body, updating only when accessed properties change.

**Performance benefit:** More granular updates than ObservableObject (which invalidates entire view on any @Published change).

**Example:**
```swift
// Source: Donny Wals - @Observable in SwiftUI
// https://www.donnywals.com/observable-in-swiftui-explained/

@Observable
class GameState {
    var balance: Int = 1000  // Auto-tracked, no @Published needed
    var currentGame: String = "slots"
}

struct GameView: View {
    @Environment(GameState.self) private var state

    var body: some View {
        // Only updates when `balance` changes, NOT when `currentGame` changes
        Text("Balance: \(state.balance)")
    }
}
```

**Source:** [Medium - Understanding @Observable](https://medium.com/@sayefeddineh/understanding-observable-in-ios-17-the-future-of-swiftui-state-management-9085fe9c3ed8)

### Anti-Patterns to Avoid

- **ForEach with individual particle views:** Creates hundreds of SwiftUI views, each with render overhead. Use Canvas instead.
- **Excessive State dependencies:** Views that read many @Observable properties update more frequently. Keep dependencies minimal.
- **No minimumInterval on TimelineView:** Wastes CPU with unnecessary updates beyond display refresh rate.
- **Ignoring Instruments warnings:** Orange/red highlights in SwiftUI instrument track indicate >16ms updates that will drop frames.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Performance profiling | Custom FPS counter with DisplayLink | Xcode Instruments + SwiftUI template | Instruments shows CPU traces, memory usage, SwiftUI update bottlenecks—impossible to replicate manually |
| Memory leak detection | Manual object tracking | Memory Graph Debugger + Leaks Instrument | Auto-detects retain cycles, provides visual memory graph, tracks allocation stack traces |
| Beta distribution | Custom download system | TestFlight | Handles provisioning, over-the-air updates, crash reporting, tester management, App Review compliance |
| App Store metadata | Manual HTML/API submission | App Store Connect web UI | Required workflow, handles localization, screenshot validation, submission status |
| Frame timing analysis | Custom time measurement | Hangs and Hitches instrument | Tracks system-level responsiveness, correlates with user input, shows GPU render pipeline |

**Key insight:** Apple's tooling ecosystem for polish and submission is comprehensive and battle-tested. Custom solutions miss edge cases (e.g., background thread leaks, GPU bottlenecks) and waste development time rebuilding what already exists.

## Common Pitfalls

### Pitfall 1: Vague or Missing Gambling Disclaimer

**What goes wrong:** App gets rejected under Guideline 5.3 because disclaimer doesn't explicitly state "no real money" or is hidden in Terms of Service instead of being visible in-app.

**Why it happens:** Developers assume age rating alone signals "fake money" or place disclaimer only in App Store description.

**How to avoid:**
- Place disclaimer text prominently in-app (e.g., lobby screen footer, settings, first launch)
- Use exact wording: "This game does not offer real money gambling or an opportunity to win real money or prizes"
- Include disclaimer in App Store description AND in-app

**Warning signs:**
- Disclaimer only in privacy policy (not visible enough)
- Wording like "entertainment only" without mentioning "no real money"
- Age gate shown but no explicit disclaimer text

**Sources:** [Shopapper - Fix Gambling Rejection](https://shopapper.com/fix-apple-gambling-app-rejection-guideline-5-3/), [Gummicube](https://www.gummicube.com/blog/how-casino-apps-stay-compliant)

### Pitfall 2: Profiling Debug Builds Instead of Release

**What goes wrong:** App appears to run at 60fps in profiling, but users report lag/stutter in production because Debug builds disable compiler optimizations.

**Why it happens:** Developer runs Instruments via Xcode's Run (Cmd+R) instead of Profile (Cmd+I), or manually selects Debug scheme.

**How to avoid:**
- Always use Product > Profile (Cmd+I) which automatically uses Release configuration
- Verify build settings: Optimization Level should show "-O" (not "-Onone")
- Check Instruments header—should say "Release" not "Debug"

**Warning signs:**
- Profiling shows 60fps but users report slowness
- Build time during profiling is suspiciously fast (indicates Debug mode)
- Time Profiler shows Swift runtime overhead that wouldn't exist in optimized builds

**Source:** [SwiftLee - Build Performance](https://www.avanderlee.com/optimization/analysing-build-performance-xcode/)

### Pitfall 3: TestFlight First Build Not Passing App Review

**What goes wrong:** Developer invites external testers but build is stuck in "Waiting for Review" status indefinitely because it contains App Review violations.

**Why it happens:** TestFlight external testing requires Apple's approval for the **first build** of each app. Subsequent builds skip review unless major changes occur.

**How to avoid:**
- Submit first TestFlight build with complete metadata (description, screenshots)
- Ensure build passes all Guideline 5.3 requirements before external testing
- Use internal testing (up to 100 testers) first to validate builds without App Review

**Warning signs:**
- Build shows "Waiting for Review" for >3 days
- Missing export compliance information
- Incomplete beta app description in App Store Connect

**Source:** [Apple TestFlight - Invite External Testers](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers/)

### Pitfall 4: Physical Device Testing Skipped

**What goes wrong:** App works perfectly in Simulator but crashes/lags on actual iPhone due to thermal throttling, GPU differences, or memory constraints.

**Why it happens:** Simulator uses Mac's CPU/GPU which is more powerful than iPhone hardware. Simulator also doesn't enforce real memory limits or thermal constraints.

**How to avoid:**
- Test on physical device (ideally oldest supported model—iPhone with iOS 17.0)
- Run stress test: all 7-8 games loaded, particle effects active, sustained play
- Monitor device temperature (hot = thermal throttling = performance degradation)

**Warning signs:**
- Simulator shows 60fps but device shows frame drops
- Memory usage appears low in Simulator but device shows warnings
- App compiles but fails to run on device due to signing/provisioning issues

**Source:** [Twilio - Test on Real Device](https://www.twilio.com/blog/how-to-test-your-ios-application-on-a-real-device-html), [BrowserStack - Xcode Device Testing](https://www.browserstack.com/guide/xcode-test-app-on-iphone)

### Pitfall 5: Age Rating Configured Incorrectly

**What goes wrong:** App submitted with incorrect age rating (e.g., 13+ instead of 17+) causing App Review rejection or post-launch rating change.

**Why it happens:** Developers select "Infrequent" for Simulated Gambling instead of "Frequent/Intense", not realizing slots/casino games always qualify as "Frequent".

**How to avoid:**
- Select "Frequent/Intense" for Simulated Gambling content descriptor
- Verify age rating shows 17+ before submission
- Complete updated age rating questionnaire (required as of January 31, 2026)

**Warning signs:**
- Age rating shows 13+ (indicates "Infrequent" was selected)
- No regional ratings displayed alongside global rating
- Age rating questionnaire shows "Incomplete" status in App Store Connect

**Source:** [Apple Age Rating Updates](https://developer.apple.com/news/?id=08192019a), [Apple Age Rating Definitions](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)

### Pitfall 6: Warnings Ignored in Release Build

**What goes wrong:** App builds successfully but contains hidden bugs, deprecated API usage, or memory safety issues flagged by compiler warnings.

**Why it happens:** Developers focus on errors (build-blocking) and ignore warnings (non-blocking but indicative of problems).

**How to avoid:**
- Achieve zero warnings before submission
- Enable "Treat Warnings as Errors" in build settings (forces addressing all warnings)
- Run static analyzer (Product > Analyze) to catch memory leaks and logic errors

**Warning signs:**
- Build succeeds with yellow warning triangles in Xcode
- Warnings mention deprecated APIs (will break in future iOS versions)
- Memory safety warnings about weak/unowned references

**Source:** [Quality Coding - Xcode Warnings](https://qualitycoding.org/xcode-warnings/), [Medium - iOS Best Practices](https://medium.com/programming-with-pierre/discussing-best-practices-for-ios-app-development-1e4ffbe8e320)

### Pitfall 7: Insufficient TestFlight Tester Feedback

**What goes wrong:** TestFlight testing conducted with only 1-2 friends who don't provide critical feedback about compliance language clarity.

**Why it happens:** Success criteria specifies "at least 5 testers" but doesn't specify **quality** of feedback needed.

**How to avoid:**
- Recruit diverse testers (age range 17+, varying gambling knowledge)
- Ask specific question: "Is the disclaimer about 'no real money' clear and visible?"
- Aim for 10+ testers to account for non-response (typical 50% response rate)

**Warning signs:**
- All testers are personal friends/family who give generic "looks good" feedback
- No feedback about disclaimer visibility or clarity
- Testers only report cosmetic issues, not compliance elements

**Source:** [PixelQA - TestFlight Testing](https://www.pixelqa.com/blog/post/how-to-efficiently-test-your-ios-app-using-testflight)

## Code Examples

Verified patterns from official and community sources:

### Example 1: Profiling for 60fps with Instruments

```swift
// Source: Apple WWDC25 - Optimize SwiftUI Performance with Instruments
// https://developer.apple.com/videos/play/wwdc2025/306/

// Step 1: Build for profiling (automatically uses Release configuration)
// Product > Profile (Cmd+I) in Xcode

// Step 2: Select "SwiftUI" template in Instruments
// Includes: SwiftUI instrument, Time Profiler, Hangs & Hitches

// Step 3: In your stress test scenario, load all games
struct LobbyView: View {
    @State private var allGamesLoaded = false

    var body: some View {
        ScrollView {
            ForEach(allGames) { game in
                GamePreviewCard(game: game)
                    .onAppear {
                        // Trigger all particle systems for profiling
                        game.triggerParticles()
                    }
            }
        }
        .onAppear {
            // Profiling scenario: load all 7-8 games
            allGamesLoaded = true
        }
    }
}

// Step 4: Analyze SwiftUI instrument track
// - Orange highlights = 16-33ms (30-60fps)
// - Red highlights = >33ms (<30fps)
// Expand "Update Groups" to see specific view body updates
```

### Example 2: Optimizing Canvas Performance

```swift
// Source: Medium - Advanced SwiftUI Rendering
// https://medium.com/@mrhotfix/advanced-swiftui-rendering-canvas-particle-effects-and-metal-shaders-1cd9fe6d79d9

struct ParticleEffectView: View {
    @State private var particles: [Particle] = []

    var body: some View {
        // GOOD: Single Canvas renders all particles in one GPU pass
        TimelineView(.animation(minimumInterval: 1.0/60.0)) { timeline in
            Canvas { context, size in
                for particle in particles {
                    var particleContext = context
                    particleContext.opacity = particle.opacity
                    particleContext.translateBy(x: particle.position.x, y: particle.position.y)

                    // Cache resolved text for emoji particles (performance optimization)
                    if let resolvedText = particle.resolvedText {
                        particleContext.draw(resolvedText, at: .zero)
                    }
                }
            }
        }
    }
}

// BAD: Each particle is a separate view (creates 100s of views)
// ForEach(particles) { particle in
//     Text(particle.emoji)
//         .position(particle.position)
//         .opacity(particle.opacity)
// }
```

**Source:** [Patreon Engineering - Live iOS Reactions](https://www.patreon.com/posts/live-ios-with-123319126)

### Example 3: Compliance Disclaimer Implementation

```swift
// Source: Pulsz Casino App (App Store approved example)
// https://apps.apple.com/us/app/pulsz-online-casino-games/id1594248922

struct LobbyView: View {
    var body: some View {
        VStack {
            // Main lobby content
            GameGridView()

            Spacer()

            // REQUIRED: Prominent disclaimer
            Text("This game does not offer real money gambling or an opportunity to win real money or prizes")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
        }
    }
}

// Also add to Settings view for additional visibility
struct SettingsView: View {
    var body: some View {
        Form {
            Section(header: Text("Legal")) {
                Text("Disclaimer")
                Text("This game does not offer real money gambling or an opportunity to win real money or prizes. This app is intended for adult audiences (17+) for amusement purposes only.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
```

### Example 4: Memory Leak Detection with Instruments

```swift
// Source: Kodeco - SwiftUI Cookbook - Finding Memory Leaks
// https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/9-finding-memory-leaks-using-instruments

// Common leak: Retain cycle in closure
class GameViewModel: ObservableObject {
    @Published var balance: Int = 1000

    func startAutoSave() {
        // BAD: Strong reference cycle
        // Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
        //     self.saveBalance()  // `self` captured strongly
        // }

        // GOOD: Weak self to prevent cycle
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.saveBalance()
        }
    }

    func saveBalance() {
        // Persist balance
    }
}

// To detect leaks:
// 1. Product > Profile (Cmd+I)
// 2. Select "Leaks" template
// 3. Record and use app
// 4. Red markers in timeline = memory leaks
// 5. Click leak to see stack trace
```

**Source:** [Swift.org - Debugging Memory Leaks](https://www.swift.org/documentation/server/guides/memory-leaks-and-usage.html)

### Example 5: TestFlight Beta Testing Information

```swift
// No code—configuration in App Store Connect

// What to provide in TestFlight section:
// 1. Beta App Description
//    "Test our new social casino game featuring 7+ slot machines.
//     Help us verify that disclaimer language is clear and visible.
//     NOTE: This game uses virtual currency only—no real money gambling."

// 2. Beta App Review Information
//    - First Name / Last Name: [Your name]
//    - Phone / Email: [Support contact]
//    - Sign-in required: NO
//    - Demo account: N/A (no login required)
//    - Notes: "This is a simulated gambling app rated 17+.
//              Disclaimer visible on lobby screen.
//              Please verify disclaimer clarity."

// 3. Export Compliance
//    - Uses encryption: NO (or follow compliance wizard if using HTTPS)

// 4. Tester Groups
//    - Create "Compliance Reviewers" group
//    - Add 10+ external testers
//    - Share public TestFlight link with focus on disclaimer feedback
```

**Source:** [Apple TestFlight Overview](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/)

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| ObservableObject + @Published | @Observable macro | iOS 17 (2023) | More granular view updates, automatic property tracking, simpler syntax |
| Manual FPS counters | Instruments SwiftUI template | Xcode 15/iOS 17 (2023) | Dedicated SwiftUI performance track showing view update bottlenecks |
| Age ratings: 4+, 9+, 12+, 17+ | Age ratings: 4+, 9+, 13+, 16+, 18+ | Updated January 2026 | More granular age classifications, mandatory questionnaire update by Jan 31, 2026 |
| ForEach for particles | Canvas + TimelineView | iOS 15 (2021), refined 2023+ | 10x+ performance improvement for particle systems |
| Privacy policy (optional) | Privacy Manifests (required) | Enforced May 1, 2024 | All apps must include PrivacyInfo.xcprivacy file |
| SDK flexibility | Mandatory iOS 26 SDK | April 28, 2026 | All submissions require latest Xcode/SDK after deadline |

**Deprecated/outdated:**
- **StateObject/EnvironmentObject for data flow:** Replaced by @Observable + @State/@Environment in iOS 17+. Still works but less efficient.
- **17+ age rating (old system):** Now uses 18+ for Frequent/Intense Simulated Gambling (though some sources still reference "17+" colloquially).
- **TestFlight without App Review:** First external build always requires review since ~2018. Internal testing (100 testers) still skip review.

## Open Questions

### Question 1: Privacy Manifest Requirements for Social Casino Apps

**What we know:**
- Privacy Manifests (PrivacyInfo.xcprivacy) became mandatory May 1, 2024
- Apps must declare tracking domains and API usage
- No tracking SDK = simpler manifest

**What's unclear:**
- Does this project use any "required reason" APIs (e.g., file timestamps, user defaults)?
- Are there any third-party frameworks bundled that need manifests?

**Recommendation:**
- Verify if @AppStorage (UserDefaults) requires "required reason" declaration
- Check if AVAudioEngine triggers any privacy requirements
- Plan to add minimal PrivacyInfo.xcprivacy if needed (likely just boilerplate)
- **Confidence:** MEDIUM—likely not needed for this simple app, but worth 5-minute verification

**Sources:** [Apple Privacy Manifests](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files), [Capgo Privacy Guide](https://capgo.app/blog/privacy-manifest-for-ios-apps/)

### Question 2: Actual Performance on iOS 17.0 Devices

**What we know:**
- Project targets iOS 17.0 minimum
- Success criteria: 60fps with all 7-8 games loaded
- Canvas + TimelineView is efficient for particles

**What's unclear:**
- Which specific iPhone model runs iOS 17.0 as oldest supported version?
- Does thermal throttling on older devices degrade performance over time?

**Recommendation:**
- Test on iPhone XR or iPhone 11 (oldest likely to run iOS 17.0)
- Run sustained stress test (5+ minutes) to check thermal throttling
- If unavailable, use Instruments on newest device and apply 20% performance buffer
- **Confidence:** MEDIUM—architecture should handle this, but needs physical validation

### Question 3: Regional Age Rating Variations

**What we know:**
- Global 17+/18+ rating for Frequent/Intense Simulated Gambling
- Regional ratings (Australia, Brazil, Korea) have specific requirements
- Updated questionnaire mandatory by January 31, 2026

**What's unclear:**
- Does targeting global App Store availability require answering regional questionnaires?
- Are there markets where simulated gambling apps are outright banned?

**Recommendation:**
- Complete global age rating questionnaire (Frequent/Intense Simulated Gambling)
- Initially target US/global availability only
- Expand to specific regions after verifying compliance requirements
- **Confidence:** MEDIUM—global rating should suffice for initial launch

**Source:** [Apple Age Rating Updates](https://developer.apple.com/news/?id=08192019a)

## Sources

### Primary (HIGH confidence)

- [Apple App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) - Guideline 5.3 compliance
- [Apple Age Ratings - App Store Connect](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) - Simulated Gambling definitions
- [Apple Developer News - Age Rating Updates](https://developer.apple.com/news/?id=08192019a) - January 2026 requirements
- [Apple TestFlight Overview](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) - Beta testing workflow
- [Apple Privacy Manifest Files](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files) - Privacy requirements
- [Apple WWDC25 - Optimize SwiftUI Performance with Instruments](https://developer.apple.com/videos/play/wwdc2025/306/) - Profiling techniques
- [Swift Optimization Tips (Official)](https://github.com/swiftlang/swift/blob/main/docs/OptimizationTips.rst) - Compiler settings

### Secondary (MEDIUM confidence)

- [Shopapper - Fix Gambling App Rejection](https://shopapper.com/fix-apple-gambling-app-rejection-guideline-5-3/) - Guideline 5.3 specifics
- [Pulsz Casino App Store Listing](https://apps.apple.com/us/app/pulsz-online-casino-games/id1594248922) - Approved disclaimer example
- [Hacking with Swift - SwiftUI Instruments](https://www.hackingwithswift.com/quick-start/swiftui/how-to-use-instruments-to-profile-your-swiftui-code-and-identify-slow-layouts) - Profiling tutorial
- [Donny Wals - @Observable in SwiftUI](https://www.donnywals.com/observable-in-swiftui-explained/) - Performance patterns
- [Medium - Advanced SwiftUI Rendering](https://medium.com/@mrhotfix/advanced-swiftui-rendering-canvas-particle-effects-and-metal-shaders-1cd9fe6d79d9) - Canvas optimization
- [Patreon Engineering - Live iOS Reactions](https://www.patreon.com/posts/live-ios-with-123319126) - ResolvedText caching
- [Kodeco - SwiftUI Cookbook - Memory Leaks](https://www.kodeco.com/books/swiftui-cookbook/v1.0/chapters/9-finding-memory-leaks-using-instruments) - Leak detection
- [Swift.org - Debugging Memory Leaks](https://www.swift.org/documentation/server/guides/memory-leaks-and-usage.html) - Memory debugging
- [Twilio - Test on Real Device](https://www.twilio.com/blog/how-to-test-your-ios-application-on-a-real-device-html) - Physical device testing
- [Quality Coding - Xcode Warnings](https://qualitycoding.org/xcode-warnings/) - Warning management
- [Medium - Xcode 26 Mandatory April 2026](https://medium.com/@saianbusekar/xcode-26-becomes-mandatory-in-april-2026-requirements-submission-checklist-43a9a853105e) - SDK requirements

### Tertiary (LOW confidence - WebSearch only)

- [Gummicube - Casino Apps Compliance](https://www.gummicube.com/blog/how-casino-apps-stay-compliant) - Industry overview (needs official verification)
- [Runway - App Review Times](https://www.runway.team/appreviewtimes) - Community-sourced data (timeline estimates vary)
- [Adapty - App Store Screenshots 2026](https://adapty.io/blog/app-store-screenshot-sizes-dimensions/) - Screenshot specs (verify with official Apple docs)

## Metadata

**Confidence breakdown:**
- **App Store Guideline 5.3 compliance:** HIGH - Official Apple documentation + approved app examples
- **Performance profiling techniques:** HIGH - Official Apple WWDC sessions + verified community tutorials
- **TestFlight workflow:** HIGH - Official Apple documentation
- **SwiftUI performance patterns:** MEDIUM - Mix of Apple WWDC and verified community sources (Canvas optimization)
- **Age rating specifics:** HIGH - Official Apple documentation with January 2026 updates
- **SDK/submission requirements:** HIGH - Official Apple requirements (April 2026 deadline)

**Research date:** 2026-02-13
**Valid until:** March 15, 2026 (30 days—stable domain, but App Store policies can change quarterly)

**Critical date dependencies:**
- January 31, 2026: Age rating questionnaire update deadline (PASSED—assume completed)
- April 28, 2026: iOS 26 SDK mandatory for submissions (60+ days away—ample time)
