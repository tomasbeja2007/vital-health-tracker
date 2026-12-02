# Progress

Resume rule: find the first unticked item and continue from there.

## M0. Setup
- [x] Read the full prompt
- [x] CLAUDE.md, PROGRESS.md, DECISIONS.md, KNOWN_RISKS.md
- [x] Look for reference screenshots (not provided — see DECISIONS.md)
- [x] Visual tooling: Playwright (Python) + bundled Chromium, cairosvg, ffmpeg
- [x] Fonts: Instrument Serif (OFL) bundled; condensed-digit stand-in for mock-ups
- [ ] SwiftUI / HealthKit agent skills (deferred to M2, see DECISIONS.md)

## M1. Visual target (Phase 1)
- [ ] DESIGN.md (direction, tokens, components)
- [ ] SVG art: scenes ×4 (dark + light = 8), orb, stones (6 + locked), app icon (+ Night, Mono), rendered + iterated
- [ ] mockups/shared.css with exact tokens, both themes
- [ ] 15 HTML screens
  - [ ] 01 Onboarding welcome
  - [ ] 02 Onboarding conversation
  - [ ] 03 Health permission primer
  - [ ] 04 History reveal
  - [ ] 05 Paywall
  - [ ] 06 Today dawn (Thriving)
  - [ ] 07 Today night (Low)
  - [ ] 08 Recovery detail
  - [ ] 09 Sleep detail
  - [ ] 10 Effort detail
  - [ ] 11 Vitals tab
  - [ ] 12 Health Monitor
  - [ ] 13 Trends
  - [ ] 14 Profile & Settings
  - [ ] 15 Widgets & Lock Screen
- [ ] mockups/index.html gallery with Dark/Light switch
- [ ] scripts: render_svgs.py, shoot_mockups.py, contrast_check.py
- [ ] Critique round 1 (self)
- [ ] Critique round 2 (fresh subagent design critic)
- [ ] Critique round 3 (final polish)
- [ ] STOP: send approval message

## M2. VitalCore
- [ ] Models, baseline maths, scorers, sleep assignment, source selection, zones, bedtime, milestones, insights (60+), formatting, DemoDataGenerator
- [ ] Tests (§7.2), `swift test` passes

## M3. Design system
- [ ] Theme, Typography, Motion, Haptics, every component, Component Gallery, previews

## M4. Data layer
- [ ] HealthDataSource, HealthKitDataSource, DemoHealthDataSource, HealthRepository, ScoreEngine, SwiftData models, WidgetSnapshotStore

## M5. Screens
- [ ] 1 Root / entitlement gate
- [ ] 2 Onboarding
- [ ] 3 Paywall + downsell
- [ ] 4 Today
- [ ] 5 Recovery / Sleep / Effort detail
- [ ] 6 Metric detail
- [ ] 7 Vitals + Health Monitor
- [ ] 8 Trends + Milestones
- [ ] 9 Profile & Settings
- [ ] 10 Morning reveal

## M6. Background delivery + widget snapshot
## M7. Widgets
## M8. Notifications
## M9. Polish (states, Light pass, a11y, Reduce Motion/Transparency, AX sizes, copy pass)
## M10. Blind-build verification + FIRST_BUILD.md + final report
