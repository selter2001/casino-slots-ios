# Technology Stack

**Project:** iOS Social Casino Slot Machine App
**Researched:** 2026-02-12
**Target:** iOS 17+, SwiftUI only, zero SPM dependencies

## Recommended Stack

### Core Framework
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| SwiftUI | iOS 17+ | UI Framework | Native, zero dependencies, includes all needed APIs (animation, haptics, storage). iOS 17 adds `.sensoryFeedback`, keyframe animations, and Metal shaders. |
| Metal Shaders | iOS 17+ | Visual effects | Hardware-accelerated visual effects (particles, glows, distortions) via built-in `.visualEffect()`, `.layerEffect()`, `.distortionEffect()` modifiers. Runs 60fps on all iOS 17 devices, 120fps on ProMotion. |
| Swift 5.9+ | iOS 17+ | Language | Required for iOS 17 SwiftUI features. |

### Animation System
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `.animation(_:value:)` | iOS 17+ | View animations | Explicit value binding prevents unstable animation behavior. Use over bare `.animation()`. |
| `withAnimation {}` | iOS 17+ | Explicit animations | Full control over animation timing. Use `.bouncy` and `.snappy` springs (iOS 17 simplified spring API). |
| `KeyframeAnimator` | iOS 17+ | Complex animations | Slot reel spinning, coin cascade effects. Allows per-segment timing curves (`LinearKeyframe`, `CubicKeyframe`, `SpringKeyframe`). |
| `.contentTransition(.numericText())` | iOS 17+ | Number animations | Coin counter increments. Built-in sliding animation for numeric text changes. Eliminates need for custom counter logic. |
| `TimelineView` + `Canvas` | iOS 15+ | Particle systems | Coin burst effects, win celebrations. Renders at 60fps, uses SwiftUI's `GraphicsContext` for custom drawing. |
| `scaleEffect()` | iOS 13+ | Transform animations | Fake size changes for performance. Transform-based > layout-based for smooth 60fps. |

### Haptic Feedback
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `.sensoryFeedback(_:trigger:)` | iOS 17+ | Haptic feedback | Native SwiftUI modifier. Predefined styles: `.success`, `.warning`, `.error`, `.selection`, `.increase`, `.decrease`, `.impact`, `.start`, `.stop`, `.alignment`, `.levelChange`. Replaces `UIFeedbackGenerator` (UIKit). |
| ~~`UINotificationFeedbackGenerator`~~ | iOS 10+ | ❌ Avoid | UIKit API. Use `.sensoryFeedback()` instead for SwiftUI. |
| ~~`UIImpactFeedbackGenerator`~~ | iOS 10+ | ❌ Avoid | UIKit API. Use `.sensoryFeedback()` instead for SwiftUI. |
| ~~`CoreHaptics`~~ | iOS 13+ | ❌ Avoid for this project | Overkill for casino game. Predefined `.sensoryFeedback()` styles sufficient. Only use if custom haptic patterns needed (not required per spec). |

### Persistence
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `@AppStorage` | iOS 14+ | Coin balance, settings | SwiftUI property wrapper. Auto-updates UI on value change. Wraps `UserDefaults`. Perfect for simple key-value storage (balance, high scores, settings). |
| ~~`UserDefaults` directly~~ | iOS 2+ | ❌ Avoid in SwiftUI views | No reactive UI updates. Use `@AppStorage` instead for view-bound state. |
| ~~`Core Data`~~ | iOS 3+ | ❌ Avoid | Overkill for simple persistence. Adds complexity. `@AppStorage` sufficient for coin balance and daily bonus tracking. |
| ~~`Keychain`~~ | iOS 2+ | ❌ Not needed | Secure storage unnecessary. No sensitive data (game state only). |

### Visual Effects & Graphics
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| SF Symbols 6 | iOS 17+ | All game icons | 6000+ symbols. No external assets needed. Use `.symbolVariant()` for state changes (filled/unfilled). Use `.symbolEffect()` for animations (iOS 17+). |
| `LinearGradient` | iOS 13+ | Backgrounds, buttons | Gold/orange gradients per Total Casino aesthetic. GPU-accelerated. |
| `RadialGradient` | iOS 13+ | Spotlight effects, coin glow | Neon accents, win highlights. GPU-accelerated. |
| ~~`MeshGradient`~~ | iOS 18+ | ❌ Not available | Requires iOS 18. Project targets iOS 17+. Use `LinearGradient` + `RadialGradient` instead. |
| `.blur()` modifier | iOS 13+ | Background blur, depth | Gaussian blur for modal overlays. Use sparingly (GPU intensive). |
| Material types | iOS 15+ | Glassmorphism | `.ultraThinMaterial`, `.thinMaterial`, `.regularMaterial` for depth. Auto-adapts to light/dark mode. Better than custom blur. |
| Metal Shaders (custom) | iOS 17+ | Particle effects, glows | Write custom `.metal` files for sparkle, glow, shimmer effects. Use `.layerEffect()` for 2D effects, `.distortionEffect()` for warping. Fragment shaders run 60fps minimum. |

### Layout & Structure
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `VStack`, `HStack`, `ZStack` | iOS 13+ | Layout primitives | Core layout. Keep nesting shallow for performance. |
| `LazyVGrid` | iOS 14+ | Slot grids (3x3, 5x3, 4x4) | Efficient grid layout. Only renders visible items. |
| `GeometryReader` | iOS 13+ | Responsive sizing | Adapt to screen sizes (iPhone SE to iPhone 15 Pro Max). Use sparingly (triggers layout recalculations). |
| `matchedGeometryEffect` | iOS 14+ | Shared element transitions | Coin animations between balance and bet areas. |

### State Management
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `@State` | iOS 13+ | View-local state | Coin balance, current bet, spin state. SwiftUI owns lifecycle. |
| `@StateObject` | iOS 14+ | View-owned objects | Game logic models (slot machine controller). Use over `@ObservedObject` when view creates object. |
| `@Binding` | iOS 13+ | Two-way bindings | Pass state between parent/child views. |
| `@ObservableObject` | iOS 13+ | Reactive models | Game state observable by multiple views. |
| ~~`@EnvironmentObject`~~ | iOS 13+ | ❌ Avoid for this project | Unnecessary for single-screen games. Direct `@StateObject` + `@Binding` simpler and less error-prone. |

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Haptics | `.sensoryFeedback()` (iOS 17) | `UIFeedbackGenerator` | UIKit API. Requires bridging to UIKit. Not SwiftUI-native. |
| Haptics | `.sensoryFeedback()` (iOS 17) | `CoreHaptics` | Overkill. Custom haptic patterns unnecessary for casino game. Built-in styles sufficient. |
| Persistence | `@AppStorage` | `Core Data` | Massive overkill for key-value storage. Adds 20+ files. `@AppStorage` is 1 line. |
| Persistence | `@AppStorage` | `UserDefaults` directly | No reactive updates. Manual observation needed. `@AppStorage` auto-updates views. |
| Particle effects | `TimelineView` + `Canvas` + Metal shaders | Third-party libraries (Vortex, Pow) | External dependencies forbidden per spec. Built-in APIs sufficient. |
| Number animation | `.contentTransition(.numericText())` (iOS 17) | Custom `Animatable` protocol | Reinventing the wheel. iOS 17 has built-in solution. |
| Gradients | `LinearGradient` + `RadialGradient` | `MeshGradient` | Requires iOS 18. Project targets iOS 17. |
| Architecture | Direct SwiftUI state | MVVM | MVVM fails in SwiftUI (see Pitfalls). SwiftUI views are pure functions, not objects. Use `@StateObject` + `@ObservableObject` directly. |

## Installation

**Zero external dependencies.** All APIs are built into iOS 17+ SDK.

```bash
# No npm, no SPM, no CocoaPods
# Create Xcode project targeting iOS 17+
# Enable SwiftUI in project settings
```

## API Availability Matrix

| API | iOS 17 | iOS 16 | iOS 15 | Notes |
|-----|--------|--------|--------|-------|
| `.sensoryFeedback()` | ✅ | ❌ | ❌ | Use this for haptics |
| `KeyframeAnimator` | ✅ | ❌ | ❌ | Complex animations |
| `.contentTransition(.numericText())` | ✅ | ❌ | ❌ | Number counters |
| Metal Shaders in SwiftUI | ✅ | ❌ | ❌ | Particle effects |
| `.symbolEffect()` | ✅ | ❌ | ❌ | SF Symbol animations |
| `@AppStorage` | ✅ | ✅ | ✅ | Persistence |
| `TimelineView` + `Canvas` | ✅ | ✅ | ✅ | Custom drawing |
| Material types | ✅ | ✅ | ✅ | Glassmorphism |
| `LazyVGrid` | ✅ | ✅ | ✅ | Slot grids |
| `matchedGeometryEffect` | ✅ | ✅ | ✅ | Shared transitions |

## Performance Guidelines

### DO:
- **Use `scaleEffect()` over `frame()` changes** — Transform animations are GPU-accelerated, layout animations trigger expensive recalculations.
- **Use `.animation(_:value:)` with explicit values** — Prevents unstable behavior from implicit animations.
- **Cache expensive computations** — `DateFormatter`, number formatters. Create once, reuse. Don't create in computed properties.
- **Use `LazyVGrid` for slot grids** — Only renders visible cells. Critical for smooth 60fps scrolling.
- **Prepare haptics before triggering** — Call `prepare()` on feedback generators to eliminate delay (though `.sensoryFeedback()` handles this automatically).
- **Use `@StateObject` for view-owned objects** — `@ObservedObject` causes recreation on every render. `@StateObject` is stable.
- **Keep view nesting shallow** — Excessive VStack/HStack nesting kills performance. Flatten where possible.
- **Use Material over custom blur** — Materials are optimized, auto-adapt to system appearance, include vibrancy.

### DON'T:
- **Don't use `@ObservedObject` for view-created objects** — Use `@StateObject`. `@ObservedObject` recreates objects on every view update.
- **Don't create formatters in body** — Computed properties run on every render. Move to `@State` or `@StateObject`.
- **Don't use bare `.animation()`** — Causes unpredictable behavior. Use `.animation(_:value:)` with explicit trigger.
- **Don't nest GeometryReader deeply** — Triggers expensive layout passes. Use sparingly, at top level if possible.
- **Don't overuse blur** — GPU-intensive. Use Material types where appropriate.
- **Don't use MVVM patterns blindly** — SwiftUI views are value types, not objects. MVVM brings OOP complexity SwiftUI eliminates.
- **Don't store sensitive data in `@AppStorage`** — It wraps `UserDefaults`, which is unencrypted and easily extractable. (Not relevant for casino game with fake currency.)

## Security Considerations for `@AppStorage`

**Risk:** `@AppStorage` writes to `UserDefaults`, which is:
- Unencrypted
- Stored in app's container directory
- Easily extractable via device backup or jailbreak tools

**Mitigation:** Not applicable for this project. Coin balance is non-sensitive (fake game currency). No user accounts, no real money, no personal data.

**If expanding to real money:** Migrate to Keychain for authentication tokens, user IDs, purchase receipts.

## Confidence Levels

| Area | Level | Source | Rationale |
|------|-------|--------|-----------|
| `.sensoryFeedback()` availability | **HIGH** | Apple Developer Documentation + [SwiftUI Sensory Feedback](https://useyourloaf.com/blog/swiftui-sensory-feedback/), [What's new in SwiftUI for iOS 17](https://www.hackingwithswift.com/articles/260/whats-new-in-swiftui-for-ios-17) | Multiple authoritative sources confirm iOS 17 availability. Replaces UIKit haptics. |
| `KeyframeAnimator` availability | **HIGH** | [SwiftUI Tutorial: Keyframe Animations for iOS 17](https://exyte.com/blog/keyframes-ios17), [Advanced Keyframe Animations in SwiftUI](https://blog.jacobstechtavern.com/p/swiftui-keyframe-animations) | Official iOS 17 API. Multiple tutorials confirm usage patterns. |
| `.contentTransition(.numericText())` | **HIGH** | [Animating number changes in SwiftUI](https://sarunw.com/posts/animating-number-changes-in-swiftui/), [Numeric Text Animation using ContentTransition](https://designcode.io/swiftui-handbook-numeric-text-animation-using-contenttransition/) | iOS 17 built-in API. Directly solves coin counter animation requirement. |
| Metal Shaders in SwiftUI | **HIGH** | [How to add Metal shaders to SwiftUI views](https://www.hackingwithswift.com/quick-start/swiftui/how-to-add-metal-shaders-to-swiftui-views-using-layer-effects), [Metal in SwiftUI: How to Write Shaders](https://blog.jacobstechtavern.com/p/metal-in-swiftui-how-to-write-shaders) | iOS 17 feature. Confirmed 60fps performance on all iOS 17 devices. |
| `TimelineView` + `Canvas` for particles | **HIGH** | [Advanced Animations in SwiftUI: Using TimelineView and Canvas](https://commitstudiogs.medium.com/advanced-animations-in-swiftui-using-timelineview-and-canvas-cf71fbcb2f11), [How to create custom animated drawings with TimelineView and Canvas](https://www.hackingwithswift.com/quick-start/swiftui/how-to-create-custom-animated-drawings-with-timelineview-and-canvas) | Available iOS 15+. Well-documented pattern for particle systems. |
| `@AppStorage` limitations | **HIGH** | [Mastering SwiftUI: Best Practices for @AppStorage](https://medium.com/@ramdhas/mastering-swiftui-best-practices-for-efficient-user-preference-management-with-appstorage-cf088f4ca90c), [SecureStorage in Swift: A Safer Alternative to AppStorage](https://medium.com/pickme-engineering-blog/securestorage-in-swift-a-safer-alternative-to-appstorage-f4d8401e4d88) | Security limitations well-documented. Not an issue for this project. |
| SF Symbols 6 usage patterns | **MEDIUM** | [SF Symbols Mastery: Icons That Scale Perfectly in SwiftUI](https://21zerixpm.medium.com/sf-symbols-mastery-icons-that-scale-perfectly-in-swiftui-63488887e0d0), [SF Symbols guide for SwiftUI and UIKit](https://tanaschita.com/ios-sf-symbols/) | General patterns confirmed. SF Symbols 6 specific features need official Apple docs verification. |
| Performance best practices | **MEDIUM** | [10 SwiftUI Performance Hacks Every Developer Should Know](https://medium.com/@avula.koti.realpage/10-swiftui-performance-hacks-every-developer-should-know-c400b3bc11ed), [Common Mistakes Beginners Make in SwiftUI](https://medium.com/@garejakirit/common-mistakes-beginners-make-in-swiftui-and-how-to-fix-them-5a4a6d48701e) | Based on community best practices. Consistent across multiple 2025/2026 sources. |
| MVVM anti-pattern | **MEDIUM** | [Why MVVM Fails in SwiftUI](https://medium.com/@redhotbits/why-mvvm-fails-in-swiftui-47f73b05b458) | Single opinionated source. Controversial take. Others still recommend MVVM. Flag for validation. |

## Stack Decisions Summary

1. **SwiftUI iOS 17+ only** — All required APIs available natively. No UIKit bridging needed.
2. **Zero SPM dependencies** — Spec requirement. Built-in APIs sufficient (Metal shaders, TimelineView+Canvas, `.sensoryFeedback()`).
3. **`.sensoryFeedback()` over UIKit haptics** — Native SwiftUI. Simpler API. iOS 17 requirement met.
4. **`@AppStorage` for persistence** — Reactive, simple, sufficient for game state. No Core Data complexity.
5. **Metal Shaders for particles** — Hardware-accelerated, 60fps minimum, no dependencies.
6. **`KeyframeAnimator` for complex animations** — iOS 17 API. Per-segment timing control for slot reel effects.
7. **`.contentTransition(.numericText())` for counters** — Built-in iOS 17 solution. No custom animation logic.
8. **SF Symbols only** — 6000+ icons. No asset management. Scales perfectly. Supports color customization.
9. **Avoid MeshGradient** — iOS 18+. Use `LinearGradient` + `RadialGradient` instead.
10. **Direct state management over MVVM** — Use `@StateObject` + `@ObservableObject` without forcing MVVM structure. SwiftUI views are value types.

## Sources

**Animation & Visual Effects:**
- [How Your Views Actually Move | SwiftDifferently](https://www.swiftdifferently.com/blog/swiftui/swiftui-animations-deep-dive)
- [What's new in SwiftUI for iOS 17](https://www.hackingwithswift.com/articles/260/whats-new-in-swiftui-for-ios-17)
- [Advanced Keyframe Animations in SwiftUI](https://blog.jacobstechtavern.com/p/swiftui-keyframe-animations)
- [SwiftUI Tutorial: Keyframe Animations for iOS 17](https://exyte.com/blog/keyframes-ios17)
- [Advanced Animations in SwiftUI: Using TimelineView and Canvas](https://commitstudiogs.medium.com/advanced-animations-in-swiftui-using-timelineview-and-canvas-cf71fbcb2f11)
- [How to create custom animated drawings with TimelineView and Canvas](https://www.hackingwithswift.com/quick-start/swiftui/how-to-create-custom-animated-drawings-with-timelineview-and-canvas)

**Particle Effects:**
- [GitHub - twostraws/Vortex: High-performance particle effects for SwiftUI](https://github.com/twostraws/Vortex)
- [Using SwiftUI Effects Library: How to Add Particle Effects to iOS Apps](https://getstream.io/blog/using-swiftui-effects-library-how-to-add-particle-effects-to-ios-apps/)

**Haptic Feedback:**
- [SwiftUI Sensory Feedback](https://useyourloaf.com/blog/swiftui-sensory-feedback/)
- [How to add haptic effects using sensory feedback](https://www.hackingwithswift.com/quick-start/swiftui/how-to-add-haptic-effects-using-sensory-feedback)
- [Unlock the Power of Core Haptics in SwiftUI](https://medium.com/@dhavaljasoliya8/unlock-the-power-of-core-haptics-in-swiftui-a91d7c40efbb)

**Persistence:**
- [Mastering SwiftUI: Best Practices for Efficient User Preference Management with @AppStorage](https://medium.com/@ramdhas/mastering-swiftui-best-practices-for-efficient-user-preference-management-with-appstorage-cf088f4ca90c)
- [What is the @AppStorage property wrapper?](https://www.hackingwithswift.com/quick-start/swiftui/what-is-the-appstorage-property-wrapper)
- [SecureStorage in Swift: A Safer Alternative to AppStorage](https://medium.com/pickme-engineering-blog/securestorage-in-swift-a-safer-alternative-to-appstorage-f4d8401e4d88)

**Number Animation:**
- [Animating number changes in SwiftUI](https://sarunw.com/posts/animating-number-changes-in-swiftui/)
- [Numeric Text Animation using ContentTransition](https://designcode.io/swiftui-handbook-numeric-text-animation-using-contenttransition/)

**Metal Shaders:**
- [How to add Metal shaders to SwiftUI views using layer effects](https://www.hackingwithswift.com/quick-start/swiftui/how-to-add-metal-shaders-to-swiftui-views-using-layer-effects)
- [Metal in SwiftUI: How to Write Shaders](https://blog.jacobstechtavern.com/p/metal-in-swiftui-how-to-write-shaders)
- [GitHub - twostraws/Inferno: Metal shaders for SwiftUI](https://github.com/twostraws/Inferno)

**Mesh Gradients:**
- [Creating a mesh gradient in SwiftUI](https://www.createwithswift.com/creating-a-mesh-gradient-in-swiftui/)
- [Mesh Gradients in SwiftUI explained](https://www.donnywals.com/getting-started-with-mesh-gradients-on-ios-18/)

**Visual Effects:**
- [Special effects in SwiftUI: blurs, blending, and more](https://www.hackingwithswift.com/books/ios-swiftui/special-effects-in-swiftui-blurs-blending-and-more)
- [Blur effect and materials in SwiftUI](https://swiftwithmajid.com/2021/10/28/blur-effect-and-materials-in-swiftui/)

**SF Symbols:**
- [SF Symbols Mastery: Icons That Scale Perfectly in SwiftUI](https://21zerixpm.medium.com/sf-symbols-mastery-icons-that-scale-perfectly-in-swiftui-63488887e0d0)
- [SF Symbols guide for SwiftUI and UIKit](https://tanaschita.com/ios-sf-symbols/)

**Performance & Best Practices:**
- [10 SwiftUI Performance Hacks Every Developer Should Know](https://medium.com/@avula.koti.realpage/10-swiftui-performance-hacks-every-developer-should-know-c400b3bc11ed)
- [Common Mistakes Beginners Make in SwiftUI (And How to Fix Them)](https://medium.com/@garejakirit/common-mistakes-beginners-make-in-swiftui-and-how-to-fix-them-5a4a6d48701e)
- [SwiftUI Best Practices for 2025: What You Need to Know](https://howik.com/swiftui-best-practices-2025)
- [Why MVVM Fails in SwiftUI](https://medium.com/@redhotbits/why-mvvm-fails-in-swiftui-47f73b05b458)
