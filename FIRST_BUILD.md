# First build

This code was written without Xcode or a Swift compiler, so it has never been built. Six separate reviews read every file against the real type definitions, and `scripts/check_consistency.sh` passes. Even so, expect a few compile errors the first time. Paste them back and each one should be a quick fix. The most likely ones are listed at the end of this file.

## 1. Tools
1. Install Xcode 26 or later from the Mac App Store and open it once so it can install its components.
2. Install XcodeGen:
   ```bash
   brew install xcodegen
   ```

## 2. Generate the project
1. Open `project.yml` and fill in the two values at the top:
   - `DEVELOPMENT_TEAM`: your 10-character Team ID, from developer.apple.com → Membership.
   - `BUNDLE_PREFIX`: your reverse domain, for example `com.yourname`.

   The App Group (`group.<prefix>.vital`) and every bundle ID are built from these two values automatically.
2. From the repository root, run:
   ```bash
   xcodegen generate
   ```
3. Open the generated project:
   ```bash
   open Vital.xcodeproj
   ```

If you change `project.yml` again later, run `xcodegen generate` again. Never edit the `.xcodeproj` by hand, because the next generate overwrites it.

## 3. StoreKit
The `Vital` scheme already has **Run → Options → StoreKit Configuration = Vital.storekit** set. If it shows "None", choose `Vital/Resources/Vital.storekit`.

It defines three products in the "Vital Pro" group:
- `vital.pro.annual`: yearly, with a 7-day free trial.
- `vital.pro.monthly`: monthly.
- `vital.pro.annual.offer`: the discounted yearly plan shown on the downsell.

To test a purchase, renewal or refund, use **Debug → StoreKit → Manage Transactions**.

## 4. Run in the Simulator (demo data)
The Simulator has no Health data. Edit the scheme (**Product → Scheme → Edit Scheme → Run → Arguments**) and tick:
- `-VitalSkipPaywall`: skips onboarding and the paywall (DEBUG builds only).
- `-VitalDemoData`: shows a generated 400-day history for one consistent person ("Jordan", Apple Watch). It has a slowly improving trend, a sick week about six weeks back and a late-night holiday about four months back.

Optional switches, all already in the scheme and unticked:
- `-VitalResetOnboarding`: runs onboarding again from the start.
- `-VitalTimeOfDay dawn|day|dusk|night`: forces a scene.
- `-VitalRecoveryBand thriving|steady|low`: forces a band.
- `-VitalAppearance dark|light|system`: forces dark, light or system appearance.

In DEBUG builds, Settings → Developer adds a component gallery, unlocks all milestones, replays the morning reveal and shows the same scene and band switches.

To run onboarding and the paywall for real, untick `-VitalSkipPaywall`. Purchases go through the StoreKit config file, so they are free and run locally.

## 5. Run on a real iPhone (real HealthKit data)
1. In the Apple Developer portal → Identifiers, open the App ID `<prefix>.vital` and enable:
   - **HealthKit**, including **Background Delivery**.
   - **App Groups**, with the group `group.<prefix>.vital`.
2. Open the widget App ID `<prefix>.vital.widgets` and enable the same App Group.
3. With automatic signing, Xcode usually does all of this when you press Run. If it fails, enable these by hand.
4. Untick `-VitalDemoData` and run the app. Grant Health access on the permission screen. If you skipped that screen, go to Settings → Health → Data Access & Devices → Vital.

The app only reads Health data and never writes to it. HealthKit never tells an app whether read access was refused, so the app shows "no data yet" states rather than errors when it was.

The widgets read a small JSON snapshot that the app writes to the App Group. They show real numbers after the app has run once.

## 6. Before you submit
- **A privacy policy URL is required for any HealthKit app.** Replace the placeholder `Brand.privacyPolicyURL` in `Vital/App/Brand.swift`. Also replace `supportEmail` and, once the App Store record exists, `appStoreID`.
- Create the three subscription products in App Store Connect with the same IDs as in section 3.
- Both privacy manifests (`PrivacyInfo.xcprivacy`) declare no tracking and no data collection, and their only required-reason API is UserDefaults. Submit with the App Privacy answer "Data Not Collected".

## 7. Tests
- **Core logic:** the `VitalCore` package has 78 XCTest cases. They cover baselines, median/MAD, night assignment (including DST), source selection, the scorers, effort, bedtime, milestones, insights and demo data. Run them with:
  ```bash
  cd Packages/VitalCore && swift test
  ```
  You can also run them from Xcode (**⌘U**).
- **App:** the `VitalTests` target uses Swift Testing and runs with **⌘U** on the `Vital` scheme.
- None of these tests has been run yet, because there was no toolchain.

## 8. Likely first-build errors and their one-line fixes
These come from `KNOWN_RISKS.md`, which has the full list with file:line.

| If Xcode says… | Fix |
|---|---|
| `nonisolated` not allowed on a type (`Theme.swift:8`, `Art/*.swift`, `Brand.swift`) | Delete the `nonisolated` keyword in front of `enum` or `struct`. |
| `@concurrent` unknown (`ScoreEngine.swift:12`, `DemoSeedPicker.swift:6`) | Make it `nonisolated static func … async` and wrap the body in `await Task.detached { … }.value`. |
| "unnecessary nonisolated(unsafe)" (`HealthKitTypes.swift:8`) | Only a warning. Delete `nonisolated(unsafe)`. |
| Main actor-isolated conformance error on `@Model` classes (`PersistentModels.swift`) | Put `nonisolated` before each of the three `@Model final class` declarations. |
| Widget `Widget` / `TimelineProvider` isolation error (`VitalWidgets.swift`, `SnapshotProvider.swift:29,40`) | Add `@MainActor` to the widget structs, or add `@Sendable` to the provider completion parameters. |
| `UNUserNotificationCenter` "sending … risks data races" (`NotificationScheduler.swift:23`) | Use `UNUserNotificationCenter.current()` locally in each method instead of the stored property. |
| `NSProcessInfoPowerStateDidChange` not found (`Motion.swift:30`) | Use `ProcessInfo.powerStateDidChangeNotification`. |
| `overflowResolution:` not found on `.annotation` (detail charts) | Delete the `overflowResolution:` argument. |
| `AxisValueLabel` has no `.font` / `.foregroundStyle` (charts) | Move the styling into `AxisValueLabel { Text(…).font(…) }`. |
| `if/else` in a Chart `ForEach` rejected (`RecoveryHistoryChart.swift:51`, `SleepHistoryChart.swift:57`) | Move it into a `@ChartContentBuilder func mark(…)`. |
| "expression too complex to type-check" (VitalCore `InsightLibrary` / `DemoDataGenerator`) | Split the flagged expression into typed `let`s. |
| `Binding(get:set:)` `@Sendable` complaint (`MainTabView.swift:72,77`) | Use `$paths[item, default: []]`. |
| `purchase()` deprecation warning (`EntitlementManager.swift`) | Harmless. Switch to `purchase(confirmIn:)` later. |
| "Multiple commands produce Info.plist" | Check that the `excludes: Info.plist` entries in `project.yml` match, then regenerate. |
| Xcode refuses `Vital.storekit` | Recreate it in Xcode's StoreKit editor with the three product IDs above. |
| Swipe-back feels odd on iOS 26 | Delete `Vital/App/NavigationSwipeBack.swift`. |

After any fix, run `bash scripts/check_consistency.sh` again. It checks asset names, product IDs, the App Group, fonts, raw hex colours, `print(` and `TODO`.
