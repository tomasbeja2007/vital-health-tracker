# Progress

Resume rule: find the first unticked item and continue from there.

## M0. Setup
- [x] Read the full prompt
- [x] CLAUDE.md, PROGRESS.md, DECISIONS.md, KNOWN_RISKS.md
- [x] Look for reference screenshots (not provided — see DECISIONS.md)
- [x] Visual tooling: Playwright (Python) + bundled Chromium, cairosvg, ffmpeg
- [x] Fonts: Instrument Serif (OFL) bundled; condensed-digit stand-in for mock-ups
- [x] SwiftUI / HealthKit agent skills (none available; APIs checked by compile reviewers instead)

## M1. Visual target (Phase 1)
- [x] DESIGN.md (direction, tokens, components)
- [x] SVG art: scenes ×4 (dark + light = 8), orb, stones (6 + locked), app icon (+ Night, Mono), rendered + iterated
- [x] mockups/shared.css with exact tokens, both themes
- [x] 15 HTML screens
  - [x] 01 Onboarding welcome
  - [x] 02 Onboarding conversation
  - [x] 03 Health permission primer
  - [x] 04 History reveal
  - [x] 05 Paywall
  - [x] 06 Today dawn (Thriving)
  - [x] 07 Today night (Low)
  - [x] 08 Recovery detail
  - [x] 09 Sleep detail
  - [x] 10 Effort detail
  - [x] 11 Vitals tab
  - [x] 12 Health Monitor
  - [x] 13 Trends
  - [x] 14 Profile & Settings
  - [x] 15 Widgets & Lock Screen
- [x] mockups/index.html gallery with Dark/Light switch
- [x] scripts: render_svgs.py, shoot_mockups.py, contrast_check.py
- [x] Critique round 1 (self)
- [x] Critique round 2 (fresh subagent design critic)
- [x] Critique round 3 (final polish)
- [x] Supporting mock-ups 16–20 (metric detail, downsell, milestone reveal, no data, calibrating)
- [x] STOP: send approval message (waiting for "approved")

## Phase 2 plan
Built by 8 parallel agents against `CONTRACT.md` (A core, B project/resources, C design system, D data/app/background/notifications, E onboarding/store/settings, F today/details, G vitals/trends, H widgets), then integration + compile review.

## M2. VitalCore
- [x] Models, baseline maths, scorers, sleep assignment, source selection, zones, bedtime, milestones, insights (70), formatting, DemoDataGenerator
- [x] Tests (§7.2): 78 XCTest cases written. NOT executed (no Swift toolchain; download.swift.org blocked). "Run" by reading; see KNOWN_RISKS.

## M3. Design system
- [x] Theme, Typography, Motion, Haptics, every component, Component Gallery, previews

## M4. Data layer
- [x] HealthDataSource, HealthKitDataSource, DemoHealthDataSource, HealthRepository, ScoreEngine, SwiftData models, WidgetSnapshotStore

## M5. Screens
- [x] 1 Root / entitlement gate
- [x] 2 Onboarding
- [x] 3 Paywall + downsell
- [x] 4 Today
- [x] 5 Recovery / Sleep / Effort detail
- [x] 6 Metric detail
- [x] 7 Vitals + Health Monitor
- [x] 8 Trends + Milestones
- [x] 9 Profile & Settings
- [x] 10 Morning reveal

## M6. Background delivery + widget snapshot
- [x] HKObserverQuery + hourly background delivery (completion on every path), snapshot written to the App Group
## M7. Widgets
- [x] Small, medium, Lock Screen circular + rectangular; read WidgetSnapshot only
## M8. Notifications
- [x] Local only: morning fallback, bedtime nudge (30 min before the suggestion), Sunday weekly recap
## M9. Polish (states, Light pass, a11y, Reduce Motion/Transparency, AX sizes, copy pass)
- [x] Skeleton / empty / calibrating / error states, Light tokens, Reduce Motion + Transparency, AX layouts, copy rules. Not visually verified on device (no Simulator).
## M10. Blind-build verification + FIRST_BUILD.md + final report
- [x] Six fresh compile reviews (core, design+widgets, app/data/store, onboarding/paywall/settings, today/details, vitals/trends) and fixes
- [x] `scripts/check_consistency.sh` clean; `Localizable.xcstrings` regenerated
- [x] FIRST_BUILD.md
- [x] Xcode-ready: `Vital.xcodeproj` generated with XcodeGen 2.44.1 (built from source on Linux) and committed; Info.plists committed; scheme defaults to demo data + skip paywall
- [x] VitalCore compiled with Swift 6.2.4 and `swift test` run: 78/78 pass (2 fixture bugs fixed, both DST date mistakes in the tests)
- [ ] First real Xcode build of the app + widgets on a Mac: paste errors back and fix
