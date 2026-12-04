# Vital — non-negotiables (read this first in every fresh context)

Source of truth: the "Build Vital" prompt (PDF). This file keeps the rules that must survive a context reset.
Resume work from `PROGRESS.md`. Log every judgment call in `DECISIONS.md` (one line + reason).
Log anything not certain to compile/behave in `KNOWN_RISKS.md` (file:line + likely fix).

## Job shape
- Phase 1 DONE (user approved with feedback, then said "go build the app NOW"; mock-ups frozen).
- Phase 1 = 15 HTML mock-ups (`mockups/`) + SVG art (`art/`) + 3 critique rounds → STOP, send the approval message (prompt §7.1).
- Phase 2 = after "approved": M2–M10 without stopping. Approved mock-ups are the visual spec.
- No questions to the user, ever. Decide tastefully, log in DECISIONS.md.
- No Xcode available: write code blind, be the compiler (§7.3). Run `scripts/check_consistency.sh` until clean.
- After each milestone from M2 on: fresh-subagent compile review of changed files.

## Product
- Name via `Brand.name` / `Brand.subtitle` only ("Vital", "Health Tracker"). Never hard-code "Vital" elsewhere in UI.
- iPhone only, iOS 26+, portrait. English, every string in `Localizable.xcstrings`. Units follow locale.
- Read-only HealthKit. No accounts, backend, analytics, network calls. Never writes to Health. No iCloud.
- Wellness, not medical: "outside your usual range"; after 3+ days "If this continues, consider checking in with a doctor."
- Never use the words "Strain", "Readiness", "Whoop Age". No copied names/copy/art from Whoop, Oura, Opal.
- Scores: Sleep 0–100 (lavender), Recovery 0–100 (Thriving ≥67 / Steady 34–66 / Low ≤33), Effort 0–100% (electric blue; user feedback: shown as a percentage, never "/10"). Vitality 0–100 (orb, shades of grey: bright silver high → graphite low; user feedback).
- Calibrating < 4 nights; "Early estimate" 4–13 nights. Baseline = rolling 30-day median, spread = MAD.
- A night belongs to the wake date (18:00 prev → 14:00). DST-safe Calendar maths; never add 86,400 s.
- Never store derived scores as truth; cache only, always recomputable.

## Stack (Phase 2)
- SwiftUI, Swift 6 mode, MainActor default isolation, @Observable, SwiftData (local only), Swift Charts, WidgetKit, StoreKit 2, HealthKit. Zero third-party deps.
- XcodeGen `project.yml`: targets Vital, VitalWidgets, VitalTests, local package `Packages/VitalCore` (Foundation only; `swift test` on Linux).
- App Group `group.$(BUNDLE_PREFIX).vital` defined once. No `UIUserInterfaceStyle` key. No `NSHealthUpdateUsageDescription`.
- HealthKit: one shared store; read status unknowable; statistics collection (cumulativeSum) for daily sums; one sleep source per night; HRV compared only to same-source baseline; observer + background delivery hourly, always call completion.
- StoreKit: Transaction.updates listener at launch; finish verified; unverified = not entitled. No way into the app without entitlement (DEBUG `-VitalSkipPaywall` only).
- Widgets never query HealthKit — read `WidgetSnapshot` JSON from App Group.

## Design rules
- No landscape scenes (user feedback): Today and the morning reveal sit on the plain `Theme.night` page colour.
- Dark is the identity (default). Light is opt-in (Settings toggle, plus "Match system"). Onboarding + paywall always dark.
- Every colour is a semantic token (asset colour set with Any + Dark). Never raw hex in views. Never `.white`/`.black` for text.
- Type: Instrument Serif for headlines/insight titles only. SF Pro UI. Labels uppercase semibold tracked +1.2, 12–13pt. Numbers SF Pro condensed bold monospacedDigit (Today rings 92pt with 38pt numbers, % at 60%; detail rings 188pt/55pt); Vitals card numbers SF light 48pt. User feedback: everything ~14% smaller and denser than the brief; glows subtle (ring glow 22%, orb halo 22%).
- Grid 4pt (4,8,12,16,20,24,32,40,56); side margins 20. Radii: cards 24, Vitals cards 28, tiles 20, chips 10, pills capsule. Always `.continuous`.
- Tab bar: custom floating glass pill, 64pt tall, 24pt above bottom safe area, Today · Vitals · Trends (sun.max, waveform.path.ecg, chart.line.uptrend.xyaxis). No "+" button.
- Motion: presses .snappy(0.25) scale 0.97; rings .spring(0.9, 0.82); sheets .smooth; onboarding lines .easeOut(0.45). Numbers .numericText. Only the orb swirl animates continuously (off under Reduce Motion / Low Power).
- Haptics via .sensoryFeedback: selection, soft impact (onboarding), success (hold/milestone), light impact (Recovery lands).
- Voice: warm, precise, short, second person. Never alarmist/preachy/"you should". No "!" except milestone reveals. Tie statements to the user's own numbers.
- Never: default List/Form styling, system blue tint, default large-title nav bars, harsh shadows, pure white backgrounds, truncated labels, bare "No data", inconsistent radii, competing gradients, rainbow charts, emoji, spinners (use skeletons), all gridlines, unit-less numbers, centred body >2 lines, lorem ipsum, random SF Symbol weights (.medium).
- Accessibility: WCAG AA both themes; status colour always paired with a word; 44pt targets; Dynamic Type to AX5; Reduce Transparency → solid surfaceRaised.
- Views < ~150 lines per file; precompute values, avoid giant ternary chains.
