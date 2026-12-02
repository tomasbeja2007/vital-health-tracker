# Vital — design

> The minutes before sunrise, seen from a mountain hut: deep slate night, a soft teal glow on the horizon,
> and numbers that feel as precise as instruments and as calm as the sky.

## 1. Direction in three borrowed instincts, one voice

| Layer | Borrowed instinct | Where it lives in Vital |
|---|---|---|
| Spine (precision) | Dense, honest numbers, scores in thick rings, baseline under every value | Score rings, condensed digits, `BaselineRow`, charts |
| Soul (calm) | One cinematic scene, editorial serif, tinted stacked cards | Today `SceneHeader`, Instrument Serif headlines, Vitals cards, Trends horizon |
| Craft (glow) | Near-black world, teal bloom, frosted glass, gradient-edge buttons, one-line onboarding | `GlassCard`, `GlowButton`, tab bar, onboarding |

**The one memorable thing:** the Vitality orb sitting in a painted mountain dawn above three instrument rings.
Everything around it stays quiet: one gradient per screen (the scene *or* the glow bloom, never both competing),
hairline glass edges, no decorative rules.

**Restraint rules**
- Only the orb is iridescent. Charts are single-hue (or band-coloured bars with a word nearby).
- One accent per card: the metric's tint family. Status words always accompany status colours.
- Serif = feelings (headlines, insight titles). Condensed = measurements. SF = everything else.
- Numbers are never unit-less. Every value has a baseline or a range next to it.

## 2. Colour tokens (Theme.swift = asset colour sets, Any/Light + Dark)

| Token | Dark | Light |
|---|---|---|
| `night` (app base) | `#0E1216` | `#F2F1EC` (Mist) |
| `deepNight` (onboarding/paywall) | `#05080A` | `#05080A` (always dark) |
| `surface` | `#161B20` | `#FFFFFF` |
| `surfaceRaised` | `#1E252B` | `#FAFAF7` |
| `stroke` | white 8% | black 8% |
| `glowTeal` | `#2E6B5C` | `#7FC8B4` |
| `textPrimary` | `#F2F4F5` | `#14181B` |
| `textSecondary` | `#9AA5AE` | `#56616A` |
| `textTertiary` | `#808D97` (brief: `#5E6A73`, tuned for AA) | `#626C75` (brief: `#8A949C`, tuned for AA) |
| `washText2` (units/range labels on Vitals washes) | `#BAC3CA` | `#56616A` |
| `sleep` | `#A9B4F0` | `#5B63C9` |
| `effort` | `#3FA3FF` | `#1A7BE0` |
| `thriving` | `#22E3A0` | `#0E9E74` |
| `steady` | `#F5C94A` | `#A97800` (brief `#B98300`, tuned for 3:1 on Mist) |
| `low` | `#FF6B5E` | `#D9453A` |
| Stage awake / REM / core / deep | `#FF9F7A` `#9F8CFF` `#5E8CFF` `#2E4BB8` | `#E5804F` `#7A66E8` `#3F6FE6` `#1F3A9E` |
| Stress calm / balanced / elevated / high | `#5FD3C4` `#9CC59A` `#F5C94A` `#FF8B5E` | `#23877B` `#5A8757` `#A97800` `#D9693A` (tuned for 3:1) |
| Tints: HRV, RHR, resp, SpO₂, temp, steps, VO₂, weight, cycle | `#3FC6B5` `#FF7A8A` `#7CC4FF` `#55D6F0` `#FFB38A` `#B8E06A` `#B48CFF` `#D9C7A1` `#E58CD6` | wash = dark hex; text/icon "ink" variants below |
| Tint inks (Light, text on washes, ≥3:1) | = tint | hrv `#2F9386` rhr `#CC626E` resp `#598DB8` spo2 `#3A92A3` temp `#AD7A5E` steps `#799446` vo2 `#9070CC` weight `#94876D` cycle `#B36DA7` |
| Orb gradient | teal `#6EF3D6` → lavender `#B9BAE9` → peach `#FFC7A8` → teal | same, deeper rim + soft shadow |

**Surfaces**
- Dark base: `night` + radial `glowTeal` @22% blooming from top centre. Glass card: white 6% + blur + 1px top-edge highlight white 10%.
- Vitals cards: linear tint wash 22% (top-left) → 8% (bottom-right) over `surface`. Light: 16% → 5% over white.
- Onboarding / paywall: `#05080A` + teal glow @35%. Always dark.
- Light base: Mist + glow `#7FC8B4` @18%. Frosted white 72% + blur + 1px black 6% stroke + shadow y6 blur20 black 6%.

## 3. Type

| Token | Spec | Use |
|---|---|---|
| `display` | Instrument Serif 34 | Onboarding lines, paywall title, milestone reveal |
| `headline` | Instrument Serif 26 | Daily headline, Trends story, detail insight |
| `title` | SF 20 semibold | Sheet titles, section titles |
| `body` | SF 16 | Copy |
| `caption` | SF 13 | Baselines, footnotes |
| `label` | SF 12 semibold, uppercase, tracking +1.2 | Ring labels, status words, section headers |
| `metricXL` | SF condensed bold 64, monospaced digits | Detail ring centres |
| `metricL` | SF condensed bold 44 | Today rings (% at 60%, baseline-aligned) |
| `metricM` | SF condensed bold 28 | Rows, tiles, suggestion card |
| `vitalNumber` | SF light 56 | Vitals card numbers |

Mock-ups: `-apple-system` → bundled Inter; condensed digits → bundled Roboto Condensed (stand-in for SF Pro Condensed).

## 4. Layout and components

Grid 4 pt (4 8 12 16 20 24 32 40 56), side margins 20. Radii: cards 24, Vitals cards 28, tiles 20, chips 10, pills capsule (continuous corners).

| Component | Anatomy |
|---|---|
| `ScoreRing` | 10pt track (stroke 8%), 10pt round-capped arc in score colour with a soft same-colour glow; condensed number centred; uppercase label + chevron below. Optional faint range arc (score colour @28%, 4pt, outside the track). |
| `MetricRangeSlider` | 4pt capsule track (stroke), personal range segment in tint @45%, 14pt knob (white ring, tint fill), min/max caption labels. |
| `TintedMetricCard` | 132pt, radius 28, tint wash; left: icon chip + title + status word, big light number + unit; right: range slider. |
| `BaselineRow` | 36pt icon chip (radius 10, tint 16%), uppercase label, "30-day: 54" caption; right: condensed value + unit, delta arrow in band colour. |
| `GlassCard` | radius 24, glass fill, top highlight. Reduce Transparency → solid `surfaceRaised`. |
| `GlowButton` | 56pt capsule, deep fill, 1.5pt gradient edge (`#48533B → #2E6B5C → #3C5053` mapped to Vital teal/olive), inner glow. Hold variant fills left→right over 1.2 s. |
| `PillButton` | glass capsule, 44pt min height, label 15 medium. |
| `DatePill` | glass capsule: chevron · "Today" · chevron; "›" disabled on today. |
| `StatusChip` | capsule, tint 14% fill, label token in tint. Always a word. |
| `SceneHeader` | procedural scene, 46% of screen height, band overlay 10%, mist drift 40 s, fades into base over bottom 30%. |
| `VitalityOrb` | sphere of layered radial gradients + 8 s angular swirl, specular, outer glow in band colour. States dim / calibrating / alive. |
| `Hypnogram` | stepped stage lanes (Awake top → Deep bottom), stage colours, hour axis, 3 labels max. |
| `ZoneBars` | five horizontal capsules, calm ramp teal → blue → violet → peach → coral, minutes right-aligned. |
| `SparkLine` | 1.5pt line in tint, today's dot with halo, no axes. |
| `ChartTooltipPill` | glass capsule above the selection, value + date. |
| `ConversationLine` | serif 34; previous lines 35% opacity, 2pt blur, slide up 24pt. |
| `RollingNumber` | per-digit vertical roll, condensed, gradient text on the main figure. |
| `MilestoneStone` | low-poly crystal PDF; locked = rough grey uncut version, no glow. |
| `SectionHeader` | label token + optional trailing chevron/action. |
| `EmptyStateView` | dim orb, serif line, one sentence, primary + secondary action. |

Tab bar: floating glass pill, 64 pt tall, 24 pt above the bottom safe area, selected tab gets a filled glass capsule. Content scrolls under a fade mask.

## 5. Motion & haptics
Presses `.snappy(0.25)` scale 0.97 · rings `.spring(0.9, 0.82)` · sheets `.smooth` · onboarding lines `.easeOut(0.45)` · numbers `.numericText()`.
Morning reveal ≈1.4 s: scene night→dawn, orb breathes, rings draw Sleep→Recovery→Effort staggered 120 ms, digits count up, one light haptic when Recovery lands. Reduce Motion: 250 ms crossfade, complete.

## 6. The demo day (every mock-up agrees)

Person: **Jordan Lee**, born 1991, Apple Watch. Tracking since Mar 2024. Health data since Mar 2019.
Day: **Tue, Mar 10**, opened at 08:12 (dawn).

| Metric | Today | 30-day baseline / range |
|---|---|---|
| Sleep score | 84 (lavender) | 30-day avg 79 |
| Asleep / in bed | 7h 42m / 8h 14m, efficiency 93% | need 8h 05m |
| Stages | Deep 1h 22m · REM 1h 36m · Core 4h 44m · Awake 32m | restorative 2h 58m (39%) |
| Bedtime / wake | 23:12 → 07:26 | usual wake 07:00 → tonight 22:40 suggested |
| Recovery | 78% Thriving | 30-day avg 61 · median 62 |
| HRV | 62 ms | 54 · range 44–66 |
| Resting HR | 52 bpm | 55 · range 50–58 |
| Respiratory rate | 14.6 br/min | 14.5 · range 13.9–15.3 |
| Blood oxygen | 97% | 97 · range 95–99 |
| Wrist temp | +0.1 °C | ±0.5 |
| Effort | 6.2 (suggested 6.0–8.5) | 30-day avg 5.4 |
| Zones (min) | Z1 37 · Z2 24 · Z3 26 · Z4 10 · Z5 2 | |
| Workout | Outdoor Run 06:05–07:15, 70 min, avg HR 151, +5.7 effort | |
| Steps / active / exercise | 12,486 · 842 kcal · 74 min | 8,410 · 520 kcal · 34 min |
| VO₂ max | 46.2 ml/kg·min | |
| Weight | 71.4 kg | |
| Stress | Calm, last reading 08:04 | |
| Vitality | 81 | |

Night variant (screen 07): **Thu, Mar 5**, 22:14, a rough day — Recovery 29% Low, Sleep 58, Effort 2.1 (suggested 1.5–4.0), resting HR 61 outside range, stress Elevated 21:48.
