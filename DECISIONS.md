# Decisions

One line each: decision — reason.

## M0
- The repository root is the `Vital/` project folder (so `project.yml`, `Vital/`, `Packages/` sit at the root) — the repo exists only for this app; nesting another `Vital/` would give `Vital/Vital/Vital/`.
- Reference screenshots (Opal zip, Whoop, Oura) were not attached: only the PDF was uploaded; checked the uploads folder, working directory and `~/Downloads`. Working from the written direction in §1 and §3 — the brief describes every reference element in detail.
- Installed `playwright` (Python, pointed at the pre-installed Chromium) and `cairosvg` with pip; ffmpeg was already present — needed for screenshots and SVG→PNG.
- SwiftUI Pro / SwiftUI Expert / swift-ios-skills install deferred to the start of M2 — Phase 1 is HTML/SVG only, so they add nothing until Swift is written; frontend-design (Anthropic) was already available and is used for Phase 1.
- Instrument Serif Regular + Italic (OFL) downloaded from google/fonts into `Vital/Resources/Fonts/` and `mockups/fonts/` — the brief's first choice was available.
- Mock-ups use `-apple-system` first; on non-Apple machines they fall back to bundled Inter (UI) and Roboto Condensed (as a stand-in for SF Pro Condensed digits) — SF Pro can't be bundled (licence) and the Linux screenshot machine has no SF.

## M1 (Phase 1)
- Art is procedural Python (`scripts/gen_art.py`) with a mulberry32 PRNG and cosine value noise — the same maths ports 1:1 to SwiftUI `Canvas`, so scenes stay seeded and resolution-independent.
- Ridgelines use "ridged" noise (sharp peaks, soft valleys) with 5 layers and a mist band in the middle valley — first pass with plain noise read as flat pale shelves.
- Light scenes use hand-picked palettes instead of mixing the dark ones toward white — mixing produced grey, lifeless skies.
- Milestone stones are a tiny low-poly lathe renderer (profile × sides, flat-shaded facets, hue drifts with facet normal for iridescence); locked = jittered grey version with no glow.
- App icon: orb at 62% scale resting on one ridge with a teal rim light; Light (default) / Dark (deeper, faint stars) / Tinted (greyscale) + alternates Night (stars) and Mono (silver). Checked at 60 px.
- SVGs are rendered with Chromium (Playwright) rather than cairosvg, because blur filters must match what the HTML mock-ups show.
- Mock-ups draw rings, sliders, sparklines and charts from data attributes with ~250 lines of vanilla JS (`mockups/shared.js`) — guarantees identical components across 15 screens; no libraries, no network.
- SF Symbols can't be used in HTML, so mock-ups use a small hand-drawn 24-pt stroke icon set that approximates SF Symbols at .medium; the app will use the real SF Symbols.
- Today adds a quiet "Good morning, Jordan" serif greeting over the sky (date label above) — the sky area between top bar and rings was empty, and it is the warmest place to use the name from onboarding.
- Over-scene text rule: status bar/greeting follow the scene (ink on light dawn/day, white elsewhere); ring numbers and labels use ink in Light for every scene, because the ring zone always sits where the scene fades into Mist.
- Tab bar sits 24 pt above the bottom screen edge (inside the home-indicator safe area, like iOS 26's own floating bar) — 24 pt above the safe-area inset floated it 58 pt up and wasted space.
- Tab bar is 300 pt wide, centred; tabs are equal thirds.
- Health Monitor / Stress tiles drop the label chevrons (whole tile is the tap target); "ELEVATED" needs the time on its own line, so both tiles put "Last reading hh:mm" under the state word.
- Detail screens keep the floating tab bar (they are pushed inside the Today tab) and use a custom nav: glass back circle, centred title + date.
- Sync dot uses the calm teal (not the Recovery band colour) so it never reads as a score.
- Demo person: Jordan Lee, born 1991, Apple Watch; demo day Tue Mar 10 (dawn, Thriving 78); night variant Thu Mar 5 (Low 29). All numbers are cross-checked in DESIGN.md §6 (e.g. Effort 6.2 = TRIMP 213 from the zone minutes; bedtime 22:40 = 07:00 − 8h05 − 15 min).
- Recovery's 30-day bar chart, the Effort-vs-Recovery chart and the night screen share one 30-day series, so the "rough patch on the 5th" is visible everywhere.
- Trends bubbles sit on the horizon at the three area scores (Sleep health 79, Heart health 61, Activity 46) — mapping Effort's 0–10 directly would stack two bubbles on top of each other.
- Paywall shows annual as "$4.99/mo, $59.99 billed yearly" with a "7 days free" badge; small print states price, period, trial and auto-renew terms.
- Light-mode contrast: tertiary text, steady/elevated and the stress colours were deepened, and each metric tint gets a darker "ink" variant for text on its wash (the brief's "~20% darker" failed 3:1 on several washes). Dark-mode units on tinted washes use a brighter `washText2`. `scripts/contrast_check.py` passes with 0 failures.
- Vitals card numbers that are wider than the column (12,486 steps, 46.2 VO₂ max) step down from 56 pt to 46–50 pt instead of truncating.
- Range-slider min/max labels splay outwards when the personal range is narrow, so they never overlap.

## M1 — critique rounds 2–3
- Kept brief copy over the round-2 critic where the brief wrote it verbatim: "Tap to continue", "with your iPhone nearby", "Let's make it beautiful", the coral→teal Trends horizon — the brief is the source of truth; only layout/contrast around them changed.
- Kept the Sleep detail's 136 pt ring + stat grid (critic wanted 220 pt like Recovery/Effort) — Sleep's hero is duration and the hypnogram, the score is secondary.
- History reveal uses "21 million steps" — 2019→2026 at ~8,400 a day; the earlier 4.1 million contradicted the baseline.
- Trends area cards use a ring on the same 0–100 area scale as their bars, tinted by area (sleep lavender, heart rose, activity blue) — a ring in a band colour beside a different-coloured status word read as a contradiction.
- Settings icon chips are monochrome except the Plan row — fifteen tinted chips read as a copy of iOS Settings.
- Hypnogram Deep stage lifted to #3A5BD0 in mock-ups/art — #2E4BB8 sat near 2:1 on the card.
- Temp/steps/weight washes on Vitals use 16% (not 22%) in Dark — warm hues went muddy at 22% over the slate base.
- Bar charts fill Steady with the vivid amber (#F5C94A) in both themes; the deeper Light `steady` is for text only — the deep ochre at 45% looked khaki.
- Lower-Vitality orb (`mid`) shifts the swirl toward peach/rose so a Low day looks different at a glance (07 vs 06).
- Effort shows "/10" at 40% size wherever it appears (rings, Vitals, widgets, lock screen); effort rings step the number down to 40 pt to fit.
- Glass: white 6% fill with a 1 px top rim fading out, denser blur on the tab bar, and a fade mask from 40% — flat grey slabs did not read as glass.
- Added five supporting mock-ups (16 metric detail, 17 downsell, 18 milestone reveal, 19 no data, 20 calibrating) — the critic flagged them as missing states; they are the spec for M5's metric detail, downsell, milestone and empty states.
- Calibrating rings show "2 of 4 nights" in the centre instead of a score, with a slow sweeping arc; the headline names the morning scores arrive (Thursday = night 4).
- Downsell offers $39.99/year once, without a trial, and returns to plans — a plain one-time offer, not a countdown.
- Milestone reveal shows only the date found, no social counts ("x% of people") — Vital has no backend, so such numbers would be invented.
- History-reveal ghost digits are blurred and masked to a motion trace — in a still frame the cropped digits looked like a glitch.

## Phase 1 feedback (user)
- Effort is shown as a percentage 0–100% (user: "2.1/10 should mean 21%"); suggested ranges, workout contributions and charts follow (60–85%, +57%). The TRIMP maths is unchanged; the 0–10 value is ×10.
- Everything ~14% smaller and denser (type ≥18 pt ×0.86, 16–17 pt −1; cards pad 16, sections 24, Vitals cards 116 pt); Today orb 60 pt, rings 92 pt; ring glow 22% opacity, orb halo 22% and tighter, specular softer — user found glows too strong and elements too big.
- User asked to stop polishing mock-ups and start the app; final mock-up re-shoot skipped, `mockups/shots/` predates the size change.

## H Widgets
- Widgets show scores only when the snapshot's `date` is the entry's day. Otherwise they show the calm "Open Vital to see today's scores." message, so yesterday's Recovery never appears as today's. The timeline adds an extra entry at the next midnight so stale scores clear even if the hourly refresh runs late.
- Refresh policy `.after(top of next hour)`, worked out with `Calendar.nextDate` (DST-safe).
- The widget gallery preview (`context.isPreview`) shows `WidgetSnapshot.placeholder` when nothing current is stored, so people see what the widget looks like.
- The app's Appearance setting applies only to Home Screen widgets. Lock Screen accessories follow the system (vibrant rendering) and use hierarchical styles and system text styles (headline/subheadline/title3 condensed).
- The circular Lock Screen widget uses a custom open 270° ring (matching mock-up 15), not `Gauge`. Both `accessoryCircular` gauge styles differ from the mock-up: one draws a marker, the other a closed ring.
- Both accessories sit on an `AccessoryWidgetBackground` plate, as in the mock-up.
- Every widget shows Effort and scores with "%": medium rings "84%", rectangular "Effort 62%".
- A missing single score shows a "–" ring centre (accessibility: "not available yet") or "Sleep pending" on the Lock Screen. If no score exists at all, the calm open-app message shows instead.
- The Home Screen wash is the mock-up's top radial teal glow at 30%, not 35%, toned down to match the subtle-glow feedback. The ring glow is 22% and blurred. Both are dropped outside `.fullColor` rendering; rings and the band word are `.widgetAccentable()`.
- Ring size: small 80 pt / 9 pt stroke, medium 56 pt / 6 pt. Both are slightly smaller than the mock-up (84/60) so they fit inside the system content margins.
- Widget-only helpers (`WidgetRing`, `WidgetCopy.bandWord`, `vWidgetLabel`) live in `VitalWidgets/Views/`. The widget target can't see DesignSystem components, and these names avoid clashing with app code.
- No `.privacySensitive()` on Lock Screen numbers. It could redact the scores whenever the phone is locked, which would leave the widget empty. The snapshot is readable after first unlock.

## B Project
- The App Group ID is defined once as `APP_GROUP_ID` in project-level `settings.base`. Both entitlements files use `$(APP_GROUP_ID)`, both Info.plists carry `AppGroupIdentifier = $(APP_GROUP_ID)`, and Swift reads it through `AppGroup.identifier`, so there's no second literal to drift.
- The Swift 6 / MainActor / approachable-concurrency / strict-concurrency settings sit at project level, so app, widget and tests share them and VitalCore (SPM) keeps its own nonisolated defaults.
- `Brand` and `AppGroup` are `nonisolated enum`s, so the widget, the background HealthKit callbacks and `Task.detached` can read them without hopping to the main actor.
- The terms URL is Apple's standard EULA, a real and appropriate link for auto-renewing subscriptions. The privacy URL, support email and App Store ID are placeholders marked in `Brand.swift`.
- The widget compiles only the two Instrument Serif TTFs as resources, not the whole Fonts folder, and has its own `UIAppFonts`. It gets `Localizable.xcstrings` so widget text is localizable too.
- Colour values come from `mockups/shared.css` where it differs from DESIGN.md §2: `stageDeep` dark is #3A5BD0 (lifted in M1 for contrast), and `steadyFill` is #F5C94A in both themes. `stroke` is white/black at 8% alpha.
- Tints are identical in both appearances (the wash colour); inks use the deeper Light values from DESIGN.md. `AccentColor` is calm teal (#23877B light / #5FD3C4 dark).
- The tests use Swift Testing rather than XCTest. With MainActor default isolation it avoids subclassing a nonisolated `XCTestCase`.
- `Vital.storekit` levels: annual 1, annual offer 2, monthly 3. The downsell offer is a separate product in the same group with no trial.
- The scheme includes all DEBUG launch arguments from brief §4 (disabled), not just the two the contract listed, so the Developer flags are one checkbox away.
- `check_consistency.sh` also checks banned words, "/10", hard-coded "Vital", system blue and white/black in widgets as well as Features. A deliberate exception can be silenced per line with a `// check:allow` comment.

## E Onboarding/Store/Settings
- Legal/support links use B's `Brand.termsURL`, `Brand.privacyPolicyURL`, `Brand.supportMailURL` (found in Brand.swift); "Rate" uses StoreKit's `requestReview` environment action instead of a store URL — no network, native sheet.
- Paywall ✕ is shown only until the downsell has been seen (`settings.hasSeenDownsell`); after that there is nothing to dismiss to — "no way into the app without an entitlement".
- When StoreKit returns no products the paywall shows skeleton cards while loading and a "Plans couldn't load · Try again" card on failure; no hard-coded fallback prices are ever shown (honest > pretty).
- Annual card shows the monthly equivalent rounded DOWN to the cent ($59.99/12 → $4.99, matching the mock-up); the badge reads "7 days free" when the user is eligible for the intro offer, otherwise "Save 50%" computed from live prices.
- Trial copy (timeline Day 5/Day 7 nodes, "Start my free week", "No payment due now") appears only when `isEligibleForIntroOffer` and the selected product has a free-trial intro offer; otherwise the timeline ends with "Every morning" and the CTA reads "Continue".
- Downsell copy states the saving as a computed percentage ("for 33% less") instead of "a third less", so it stays true if placeholder prices change.
- Onboarding answer pills use an equal-width two-column grid (one column at AX sizes) instead of a free-flowing wrap — avoids a custom `Layout` (isolation risk under default-MainActor) and never truncates at large type.
- "Tap to continue" on the welcome screen is static (no breathing pulse): CLAUDE.md allows only the orb swirl and scene mist to animate continuously. Same for the milestone reveal: no floating stone or rotating rays.
- "A fresh start" is shown when lifetime nights < 4 (the same threshold at which scores begin); steps line hidden when there are no steps. Steps ≥10 M roll as whole millions, 1–10 M show one decimal, below 1 M show the full count.
- The history reveal splits "You've slept / N nights / with your iPhone nearby." into three Text views around the RollingNumber (visual spec); VoiceOver reads it as one full interpolated sentence.
- Wearable pick only tunes copy: Oura/Whoop/other add "… data appears here if its Apple Health sync is on." under the Health primer and on Data sources.
- Goal "All of it" is exclusive (selecting it clears the others and vice versa); goals are stored in offer order.
- Check-ins: turning any toggle on asks for notification permission; if denied, all three switch back off with a one-line note pointing to iOS Settings. Every change reschedules with today's report.
- Sleep need: "Auto" switch plus a 7h–10h slider in 15-minute steps (instead of a long list); birth year uses a wheel picker inside a glass card (1930 … current year − 13, or "Not set").
- App icon page uses SF Symbol chips (sun.horizon / moon.stars / circle.lefthalf.filled) — appiconset images cannot be loaded as `Image` at runtime.
- Developer "Unlock all milestones" shows every stone unlocked in a debug shelf + reveal (repository owns persistence and has no unlock API in CONTRACT §4). "Trigger morning reveal" removes UserDefaults key `lastRevealDay` (type-agnostic) and closes the sheet.
- Appearance/demo/sleep-need toggles bind through small computed properties added in extensions inside my files (`AppSettings.settingsLightMode`, `.settingsMatchesSystem`, `.settingsAutoSleepNeed`, `.settingsSleepNeed`, `AppServices.settingsDemoMode` [DEBUG]) via `@Bindable`, avoiding `Binding(get:set:)` closures and their Sendable ambiguity.

## F Today/Details
- Calibrating rings show "2 · of 4 nights" in the centre (mock-up 20) with the thin sweeping arc — a nights count, never a score.
- Empty state hides the hero orb: `EmptyStateView` carries its own dim orb, and two orbs on one screen competed.
- Timeline blocks draw ink in `Theme.night` (#0E1216 on Dark; Mist on Light's deeper lavender/blue) — matches mock-up `--tl-ink` with tokens only.
- Over-scene top bar + greeting resolve tokens in their Dark variant over dusk/night skies in Light mode (`.environment(\.colorScheme, .dark)`) — DECISIONS M1 rule "white elsewhere" without raw `.white`.
- Flat deltas read "Usual", never "Steady" — Steady is a Recovery band word in amber.
- Delta colours: favourable side = thriving, unfavourable = steady amber, respiratory deviation either way = amber; always with a word.
- All clock times use the locale's short time style (`date.formatted(time: .shortened)`), including bedtime suggestions — "Units follow locale"; VitalFormat.clock is only a fallback.
- Energy is always kcal (metric/imperial does not change it; no unit setting for kJ).
- Charts: bars at 45 % opacity, the focused bar (selection, else today) full opacity with the tooltip pill — the default tooltip "Today · 78% Thriving" matches mock-up 08.
- Night pending: rings show yesterday dimmed with a "Yesterday" caption, plus a one-line "Your night is still being written" note above the headline card.
- "Why 78%?" sheet sorts contributors by |z| (strongest first) and reuses the Recovery detail contributor rows.
- Sleep detail consistency / sleep debt rows show "Bedtime and wake, last 7 days" / "Need 8h 05m" as their baseline line — no 30-day history API exists for those two values.
- Stress tile shows the last 12 hourly readings, padded with track capsules; tile hidden when `report.stress == nil`.
- Detail insights reuse `report.insightContext` (filled by the engine) plus the 30-day Recovery average.
- Morning reveal: once per day keyed "yyyy-MM-dd" in `@AppStorage("lastRevealDay")`, only for today with scores and Recovery; ≈3 s then auto-dismiss (tap to skip); Reduce Motion = final state with a 250 ms crossfade in/out.
- Zone section is hidden when Effort is estimated from movement (no heart-rate zones exist then); the ring caption says "Estimated from movement".

## G Vitals/Trends
- One `VitalsReading` (value, baseline and range in display units + status) feeds the Vitals cards, Health Monitor rows and Metric detail, so the three screens can never disagree; monitored vitals take the Health Monitor's `isWithin` verdict.
- Status words: Recovery uses its band (Thriving/Steady/Low, as mock-up 11); Sleep score ≥85 Optimal, 70–84 Good, 50–69 Fair, else Low; HRV and VO₂ max ("higher is better") by robust z: ≥1 Optimal, ≥−1 Good, ≥−2 Fair, else Low; everything else In range / Above / Below its personal range (Effort: the suggested range); Cycle day "Logged". Status words use the metric's ink colour.
- Score cards (Recovery, Sleep, Effort) use a 0–100 track; their personal range is median ± 2 spread of the previous 30 days' scores. Other tracks pad the usual range by 60 % each side and always contain today.
- Goals nudge order: Sleep before Recovery when the user picked Sleep but not Recovery; Steps + VO₂ max before the heart vitals when they picked Activity but not Heart; "All of it" keeps brief order.
- VO₂ max and Weight are sparse, so their cards show the latest reading from the last 30 days rather than only the selected day.
- Metrics with nothing to show go to the collapsed "Not available" group (Weight and Cycle day included, as mock-up 11): never-seen metrics get a device hint; metrics with a baseline but no reading that day say "No reading for this day yet. Your usual is …" (ties the hint to the user's own number).
- Cycle day's slider shows a fixed 1–28 range (no personal cycle length is computed yet).
- Units: weight kg/lb, wrist temperature °C/°F (deviation ×1.8), Settings → Units overrides the locale; steps carry the unit "steps" (no unit-less numbers).
- Health Monitor: a separate amber-edged card with the doctor sentence appears above the rows when `showsDoctorNote`; the standing footnote stays at the bottom. Nothing available → "Connect a wearable for more vitals" card.
- Metric detail opens on 30D with "About this metric" expanded (mock-up 16); the source line falls back to "Calculated by <brand> from your Apple Health data" for scores and "From Apple Health" when no source is known. Fewer than 2 points in a span → a sentence with the count instead of an empty chart.
- Detail number uses `vVitalNumber` (48 pt light) instead of the mock-up's 62 pt — Typography has no larger light token and the user asked for everything smaller.
- Trends 90D/1Y: TrendsEngine has no span input, so the pill moves the horizon bubbles — 90D = the 30-day values from `TrendsReport` (brief), 1Y = this year's average scores from `scoreHistory(365)`; story and areas stay on the engine's 30/60-day view.
- Horizon bubbles use sleep30 / recovery30 / effort30 (Effort is now 0–100 so it maps directly), falling back to the area averages; bubbles closer than 38 pt are nudged apart along the arc.
- Area status: "Looking good" when Thriving, or Steady and at/above its own baseline (thriving colour); otherwise "Needs care" (coral) — matches mock-up 13 and the horizon's two ends. Area numbers carry "%" like every other score.
- Milestone shelf haptics/reveal are E's; Trends only presents `MilestoneRevealView` full screen for unlocked stones.
- Used the design system's `.pressable()` on NavigationLinks/Buttons (plus `.contentShape`) rather than a local press style.

## C Design (M3 design system)
- Glass is a custom `GlassBackground` (ultraThin material + 4.5–7.5 % fill + 1 px top rim; Light = frosted white 72–80 % + 6 % ink edge + y6/blur20 shadow), not `.glassEffect()` — one controllable look that matches the approved mock-ups and has no SDK-signature risk; Reduce Transparency → solid `surfaceRaised`.
- Glass/knob "white" comes from tokens (`textPrimary` in Dark, `surface` in Light) via `GlassPalette(scheme:)` — the only place the design system branches on colour scheme; views elsewhere never do.
- Art palettes (scenes, orb, stones) live as literal RGB data in `Vital/Art/ArtPalette.swift`, ported 1:1 from `scripts/gen_art.py` (verified by script) — illustration data, not UI colours; UI uses Theme tokens only.
- Scene = one static Canvas (sky, stars, moon, glow, ridges, valley mist band) + a small drifting mist-blob Canvas (sine over 80 s = 40 s each way, ±6 % width) so only the mist redraws; all continuous motion runs through `AmbientClock` (TimelineView paused under Reduce Motion / Low Power Mode).
- `ScoreRing.State` is a typealias of top-level `ScoreRingState` — a nested type of a generic view cannot be named without its generic argument; `@SwiftUI.State` is used inside the ring.
- Calibrating ring keeps the approved slow sweeping 2 pt arc (2.6 s), gated like the orb/mist; it is the one "progress" motion and is not a spinner (no indeterminate loading anywhere else; skeletons shimmer, also gated).
- UI fonts map to Dynamic Type styles at the mock-up sizes (title=.headline 17, body=.subheadline 15, caption=.footnote 13, label=.caption semibold 12); serif tokens use `relativeTo:`; metric fonts are fixed (rings cap, labels wrap).
- Orb hue: Vitality ≥70 full teal palette, 45–70 blends mid→high, <45 blends low→mid (peach/rose) — continuous version of the mock-up's `.orb.mid` / `.lowv`.
- Locked milestone stones use each stone's own rough grey asset (`stone-<slug>-locked`, present in the catalog) dimmed to 60 %, rather than the single generic `stone-locked` — matches gen_art's per-stone uncut versions.
- GlowButton always renders with dark token values (it lives on always-dark onboarding/paywall and reads as the same object on in-app empty states).
- Hypnogram axis shows start, end and up to three odd full hours (01:00/03:00/05:00 as in the mock-up) that keep 14 % clear of either end; times follow the locale.
- `.pressable()` is a ButtonStyle (scale 0.97, `.vPress`); it only applies to Buttons/NavigationLinks and must not be combined with a `.buttonStyle(.plain)` closer to the button.

## D Data/App
- Repository keeps a 120-day in-memory `HealthHistory` (≥ 90 + 30 for baselines), extended backwards on demand; it is rebuilt from Health on every refresh and never persisted — only scores are cached.
- Score cache validity = FNV-1a hash of the day's inputs (30 days of summaries + nights, the day's workouts, profile, engine version); `Hasher` is seeded per launch so it cannot key persisted rows. Today is always recomputed; past days only refetch heart samples when their hash changes.
- History scores are computed oldest → newest so yesterday's Effort and recent Recovery feed each day, exactly as the live report does; heart samples for uncached days are fetched in 7-day runs.
- Demo mode never writes SwiftData (scores or milestones) — demo and real numbers must never mix in the cache.
- `-VitalRecoveryBand` / `AppServices.preview(band:)` pick the first demo seed (42…53) whose today really lands in that band, so screens, headline and scene stay consistent instead of faking a number.
- Forced time of day (DEBUG) also moves the engine's "now" to a fixed time today (dawn 07:45, day 12:30, dusk 18:45, night 22:30) and hides demo samples after it; dawn is 07:45 so the demo night has ended.
- HRV per day = mean of the single source with the most HRV samples overall when it has data that day, else that day's busiest source; series/baselines filter to the most recent source.
- Cycle day derives from menstrual-flow samples: a flow day after a ≥ 10-day gap starts a cycle; days beyond 60 are left empty.
- Lifetime totals: monthly cumulative step sums over 12 years (de-duplicated by HealthKit) and distinct wake days with any asleep sample.
- `-VitalSkipPaywall` also marks onboarding complete (unless `-VitalResetOnboarding` is passed) so simulator runs with `-VitalSkipPaywall -VitalDemoData` land in the app.
- The colour scheme is applied in `RootView` (not on the WindowGroup) so onboarding/paywall can be forced dark; appearance changes crossfade the key window with `UIView.transition(.transitionCrossDissolve, 0.35 s)`.
- All three tab stacks stay alive (opacity + hit-testing) so each tab keeps its path and scroll position; re-selecting a tab pops to root.
- Morning notification: real one at wake + 15 min (or 1 min from now) only when that night exists and before 11:00, once per day; otherwise a one-shot 09:30 fallback that never claims scores exist. Bedtime nudge repeats daily at suggested bedtime − 30 min; weekly recap Sunday 18:00. Notifications are rescheduled after each refresh.
- Profile is persisted as JSON in UserDefaults (truth) and mirrored into the SwiftData `UserProfile`; profile changes clear memory caches and rescore (the hash invalidates disk rows).
- Foreground notifications are shown as banner + list (AppDelegate is the UNUserNotificationCenter delegate).

## A VitalCore
- Sleep sessions: samples of one source closer than 2 h are one session; a session goes to the wake day whose 18:00→14:00 window contains its midpoint, so a night starting after midnight still belongs to that morning. A midpoint between 14:00 and 18:00 belongs to no night. Clipping at the window edge would have cut real sleep, so the midpoint rule is used instead.
- Overlaps inside one source resolve by specificity: deep > REM > core > awake > asleepUnspecified > in bed. Watch data nests stages inside an in-bed sample, so the most specific stage is the truth.
- Several main sessions from one source on the same wake day: the one with the most asleep minutes wins. Segments are not joined across gaps over 2 h, because that would count the gap as time in bed.
- Sleep component curves: duration = asleep/need (linear, capped); efficiency maps 65 %→0 and 95 %→100; consistency maps the mean of bedtime and wake standard deviations from 15 min (100) to 90 min (0) and needs at least 3 nights in the 7-day window; interruptions cost 15 points each. Debt = tonight's shortfall against need.
- Sleep need: the manual override replaces the 8 h base and is clamped to 6–12 h. +30 min applies when yesterday's Effort is at least 70 %. The deficit is measured against the base need.
- Recovery: a baseline needs at least 3 values before it may contribute. Logistic steepness is 1.1 with offset ln(58/42), so an at-baseline day scores 58 and the reachable range is about 6–97.
- Max HR: the 95th percentile of daily maxima between 100 and 230 bpm, needing at least 10 days and a result of at least 140; otherwise 208 − 0.7 × age, otherwise 190. A last heart-rate sample counts for 60 s.
- Movement fallback: active energy equal to its 30-day median counts as TRIMP 130, which gives 45 %; the ratio is capped at 4×; with no baseline the reference is 500 kcal.
- Health Monitor: a metric with a value but fewer than 4 earlier values has no baseline and counts as within range. Only metrics with no value today are listed as unavailable, so the calibration week doesn't say "connect a wearable".
- Stress: hourly average of daytime HR (07:00–22:59), excluding workouts plus 15 min after. A rise of < 25 % over resting is calm, < 40 % balanced, < 55 % elevated, otherwise high. No intraday HRV is available in the inputs, so HR only.
- Vitality: the VO₂ max percentile is a sex-free logistic around 44 − 0.32 × (age − 25), or 40 without an age. It is labelled an estimate, not clinical.
- Milestones: a consistent bedtime is within 30 min of the run's median on consecutive days. A Thriving week is a 7-day window with at least 5 scored days averaging 67 or more. An HRV high needs 30 earlier values from the same source. A day has data when it has a night, steps, resting HR or HRV.
- Calibration counts nights from the last 30 days, not lifetime, so a returning user whose baseline window is empty recalibrates.
- Engine gating: Sleep and Recovery are nil while calibrating; Effort is always computed, because it needs no baseline. `DailyScores.effort` is nil only when there is neither HR nor active energy.
- `DailyReport` gained `insightContext` (defaulted last init parameter) so detail screens can call `InsightSelector.pick(.recoveryDetail, context: report.insightContext, …)`. This is an additive change to CONTRACT §3.
- Additive public API beyond the contract: `TrendDirection`, `EffortPosition`, `InsightCondition`, `InsightTemplate` (its type was unspecified), `DayMath.minutesSinceNoon` / `date(on:hour:minute:)` / `date(on:minutesFromMidnight:)` / `dayCount`, scorer constants, `EffortScorer.effortScore(trimp:)`, `RecoveryScorer.mapToScore`, `MilestoneEvaluator.consistentBedtimeStreak`, `InsightSelector.fallback` / `placeholders(in:)` / `metricName`, `DailyEngine.weekTrend`, and `DemoDataGenerator.days` / `profile` / `startDay` / `sourceID`.
- Insight copy lives in VitalCore as plain English strings (VitalCore is Foundation-only). It is not in `Localizable.xcstrings`; the app is English-only, so this is acceptable for v1.
- Selection: among matching templates whose placeholders fill, the highest priority wins: out-of-range vitals are 2, vitals outside 3+ days are 3. Within that priority, the pick is weighted by specificity (1 + 2 × conditions) and seeded with SplitMix64 from the calendar date and slot (never `hashValue`).
- Demo story for Jordan: runs on Monday and Friday evenings, strength on Wednesday, HIIT on some Thursday mornings, rides on Saturday, yoga on some Sundays (about 3.8 a week). There is a sick week about 6 weeks before the end and a 10-day holiday about 4 months before it. Bedtime spread and weekend drift narrow over the year. Evening runs were chosen so the demo's usual wake stays 07:00; DESIGN.md's 06:05 run overlapped its own 07:26 wake.

## Review Design/Art/Gallery/Widgets
- `TintedMetricCard(… tint: Color? = nil, trailing:)`: optional wash override so the Recovery card can follow today's band; default keeps `Theme.tint(metric)`, so existing call sites are unaffected.
- Typography tokens are `nonisolated` (immutable `Font` values) to keep them usable from any isolation.
- VitalsCardLink passes the band tint so the Recovery card wash follows today's band; detail legend reads "Your usual band" (plain words over statistics jargon).

## User feedback: plain background, grey orb
- Mountain scenes removed everywhere (Today hero, morning reveal, Trends horizon echo, gallery); Today sits on plain `Theme.night`, no teal bloom. Scene code (`SceneView/Renderer/Geometry`, `SceneHeader`, `ScenePalette`, `Mulberry32`) deleted rather than left dead; the Settings "Scenes" toggle went with it.
- Over-scene text rule retired: Today's top bar and greeting now follow the real colour scheme (no forced Dark over dusk/night skies), because there is no sky behind them any more.
- Orb = shades of grey only. Three tones per palette (highlight/base/sheen), bright pearl silver at Vitality ≥70, deeper graphite toward 20; dim stays a flatter, darker stone grey so "no data" still reads differently. Halo is neutral (`textSecondary`, 22 %) instead of the band colour — the band is always shown in words and on the Recovery ring.
- Old orb colours (teal/lavender/peach) retired: `orbTeal/orbLavender/orbPeach` tokens and colour sets deleted. Avatar = `surfaceRaised` circle with a hairline stroke and `textPrimary` initials; onboarding `RollingNumber` gradient = `textPrimary → textSecondary` top-to-bottom fade (no hue, so nothing echoes the old orb and nothing competes with score colours).
- App icon (default, Dark, Night) re-rendered with the grey orb and a neutral halo/ridge rim (`scripts/gen_art.py`); Mono/Tinted were already grey. Horizon glow and ridge kept: it is the brand mark, not the in-app background. Frozen mock-ups are not re-shot; `mockups/assets` orb/icon SVGs regenerate with the new greys.
