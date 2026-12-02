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
