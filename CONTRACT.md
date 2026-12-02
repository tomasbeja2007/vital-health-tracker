# Vital build contract (Phase 2)

Several agents build the app in parallel. **This file is the single source of truth for every cross-agent API.**
Implement your part with EXACTLY these names and signatures. Consume other parts ONLY through these names.
If you truly need something extra from another part, add it inside your own files (e.g. an `extension` in your folder) — never edit files you do not own.

Read first: `CLAUDE.md` (non-negotiables), `DESIGN.md` (tokens, components), `DECISIONS.md` (bottom section: user feedback — Effort is 0–100 %, everything ~14 % smaller, subtle glows). Visual spec = `mockups/screens/*.html` + `mockups/shared.css` (current sizes). Brief text: `/tmp/claude-0/-home-user-vital-health-tracker/6bea9b59-ee4f-5123-a490-78e99dbf786f/scratchpad/brief.txt`.

No Swift toolchain exists in this container: write code blind, be the compiler. Use only APIs you are certain exist in the iOS 26 SDK. Log anything uncertain in **your own** section of `KNOWN_RISKS.md` (append a `## <Agent letter> …` section; never rewrite others' sections). Log judgment calls the same way in `DECISIONS.md` (append a section). Do not touch `PROGRESS.md` (the coordinator does). Do NOT run git commands (the coordinator commits).

## 0. Global conventions

- App targets compile in Swift 6 mode with `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and `SWIFT_APPROACHABLE_CONCURRENCY = YES`. So every app type is `@MainActor` unless marked `nonisolated`. Value types that cross into HealthKit callbacks / widgets / `Task.detached` must be `nonisolated struct … : Sendable`.
- VitalCore (package) has NO default MainActor isolation; all its types are `Sendable` value types / enums, `public`.
- `import VitalCore` where needed. Imports: SwiftUI, Charts, HealthKit, StoreKit, SwiftData, WidgetKit, UserNotifications — import each file's own needs explicitly.
- Strings: write user-facing text as English string literals in `Text("…")` / `LocalizedStringKey`, or `String(localized: "…")` for non-Text strings. The coordinator generates `Localizable.xcstrings` at the end by scanning the code. Never build sentences by concatenating translated fragments; use interpolation inside one literal.
- Brand: never write the word "Vital" in UI strings; use `Brand.name` via interpolation: `Text("\(Brand.name) only reads.")`.
- Colours ONLY via `Theme` tokens (section 2). Never `Color.white/.black`, never hex in views, never `.blue`/`.accentColor`.
- Fonts ONLY via `Typography` (section 2).
- Views < ~150 lines per file. Extract subviews. Precompute values; no giant ternary chains.
- Every screen file ends with `#Preview` blocks using demo data (see `PreviewSupport` in section 4).
- Effort is an Int 0–100 shown as "62%" everywhere. Never "/10".
- Never "Strain", "Readiness", "Whoop Age". Wellness voice (CLAUDE.md).
- No `print(` (use nothing, or `Logger` from `os` inside `#if DEBUG`). No `TODO`.

## 1. Folder ownership

| Agent | Owns (creates/edits only these) |
|---|---|
| A Core | `Packages/VitalCore/**` |
| B Project | `project.yml`, `Vital/App/Brand.swift`, `Vital/App/AppGroup.swift`, `Vital/Resources/**` (except Fonts already there), `Vital/Vital.entitlements`, `VitalWidgets/VitalWidgets.entitlements`, `VitalWidgets/PrivacyInfo.xcprivacy`, `VitalWidgets/Info.plist`(if needed), `Vital/Info.plist`(if needed), `scripts/check_consistency.sh`, `scripts/gen_xcstrings.py`, `VitalTests/**` |
| C Design | `Vital/DesignSystem/**`, `Vital/Art/**`, `Vital/Features/Gallery/**` |
| D Data/App | `Vital/App/VitalApp.swift`, `Vital/App/AppDelegate.swift`, `Vital/App/RootView.swift`, `Vital/App/AppServices.swift`, `Vital/App/AppSettings.swift`, `Vital/App/DebugFlags.swift`, `Vital/App/MainTabView.swift`, `Vital/Data/**`, `Vital/Notifications/**`, `Vital/Shared/**` (files compiled into BOTH app and widget) |
| E Onboarding/Store/Settings | `Vital/Store/**`, `Vital/Features/Onboarding/**`, `Vital/Features/Paywall/**`, `Vital/Features/Settings/**`, `Vital/Features/Milestones/**` |
| F Today/Details | `Vital/Features/Today/**`, `Vital/Features/Detail/**` (Recovery, Sleep, Effort detail), `Vital/Features/Reveal/**` |
| G Vitals/Trends | `Vital/Features/Vitals/**` (Vitals tab, Health Monitor, Metric detail), `Vital/Features/Trends/**` |
| H Widgets | `VitalWidgets/**` (except files B owns) |

Target membership (B writes project.yml accordingly): app target `Vital` = `Vital/**` (all subfolders). Widget target `VitalWidgets` = `VitalWidgets/**` + `Vital/Shared/**` + `Vital/App/Brand.swift` + `Vital/App/AppGroup.swift` + `Vital/DesignSystem/Theme.swift` + `Vital/DesignSystem/Typography.swift` + `Vital/Resources/Assets.xcassets` + fonts. Both link the local package product `VitalCore`. So: `Theme.swift` and `Typography.swift` must compile in an app extension (no UIApplication, no app-only types).

## 2. Design system API (Agent C implements; everyone consumes)

```swift
// Vital/DesignSystem/Theme.swift
enum Theme {
  // base
  static let night: Color          // Color("night")
  static let deepNight: Color      // always dark
  static let surface: Color
  static let surfaceRaised: Color
  static let stroke: Color
  static let glowTeal: Color
  static let textPrimary: Color
  static let textSecondary: Color
  static let textTertiary: Color
  static let washText2: Color
  static let onAccent: Color       // ink drawn on top of bright fills (= #0E1216 both modes)
  // scores
  static let sleep: Color; static let effort: Color
  static let thriving: Color; static let steady: Color; static let low: Color
  static let steadyFill: Color     // vivid amber for chart fills
  // stages
  static let stageAwake: Color; static let stageREM: Color; static let stageCore: Color; static let stageDeep: Color
  // stress
  static let calm: Color; static let balanced: Color; static let elevated: Color; static let high: Color
  // metric tints (wash) + inks (text on washes)
  static func tint(_ metric: MetricKind) -> Color
  static func ink(_ metric: MetricKind) -> Color
  static func color(for band: Band) -> Color
  static func color(for stress: StressLevel) -> Color
  static func color(for stage: SleepStage) -> Color
  // orb
  static let orbTeal: Color; static let orbLavender: Color; static let orbPeach: Color
  // spacing / radii
  static let margin: CGFloat = 20
  enum Radius { static let card: CGFloat = 24; static let vital: CGFloat = 28; static let tile: CGFloat = 20; static let chip: CGFloat = 10 }
  enum Space { static let xs: CGFloat = 4; static let s: CGFloat = 8; static let m: CGFloat = 12; static let l: CGFloat = 16; static let xl: CGFloat = 24; static let xxl: CGFloat = 32 }
}
// Vital/DesignSystem/Typography.swift
extension Font {
  static var vDisplay: Font      // Instrument Serif 29 (relative to .largeTitle)
  static var vHeadline: Font     // Instrument Serif 22
  static var vTitle: Font        // SF 17 semibold
  static var vBody: Font         // SF 15
  static var vCaption: Font      // SF 13
  static var vLabel: Font        // SF 12 semibold (use with .vLabelStyle())
  static var vMetricXL: Font     // SF condensed bold 55, monospacedDigit
  static var vMetricL: Font      // SF condensed bold 38
  static var vMetricM: Font      // SF condensed bold 24
  static var vVitalNumber: Font  // SF light 48
  static func vMetric(_ size: CGFloat) -> Font   // condensed bold monospacedDigit at size
  static func vSerif(_ size: CGFloat) -> Font
}
extension View {
  func vLabelStyle() -> some View   // uppercase, tracking 1.2, vLabel font
}
```
Asset colour set names (B creates every one with Any + Dark; C references them by these exact names):
`night, deepNight, surface, surfaceRaised, stroke, glowTeal, textPrimary, textSecondary, textTertiary, washText2, onAccent, sleep, effort, thriving, steady, steadyFill, low, stageAwake, stageREM, stageCore, stageDeep, calm, balanced, elevated, high, orbTeal, orbLavender, orbPeach, LaunchBackground, AccentColor,`
tints `tintHRV, tintRHR, tintResp, tintSpO2, tintTemp, tintSteps, tintVO2, tintWeight, tintCycle`, inks `inkHRV, inkRHR, inkResp, inkSpO2, inkTemp, inkSteps, inkVO2, inkWeight, inkCycle`.
Values: DESIGN.md §2 + `mockups/shared.css` `:root` (dark) and `:root[data-theme="light"]` (light). `AccentColor` = calm teal (#5FD3C4 / #23877B). `LaunchBackground` = #0E1216 in both. `onAccent` = #0E1216 both.
Image assets (B): `stone-first-night, stone-seven-bedtimes, stone-thirty-days, stone-thriving-week, stone-hundred-k-steps, stone-hrv-high` and `stone-locked` (SVG from `art/stones/`, preserves vector), app icons.

Components (C implements in `Vital/DesignSystem/Components/`; all `struct …: View`):
```swift
ScoreRing(value: Double, maxValue: Double = 100, color: Color, size: CGFloat = 92, lineWidth: CGFloat? = nil,
          range: ClosedRange<Double>? = nil, state: ScoreRing.State = .value, showsDisc: Bool = false,
          @ViewBuilder center: () -> Center)      // generic Center: View
ScoreRing.State: .value, .calibrating, .ghost, .dimmed
ScoreValueText(value: Int, unit: String = "%", font: Font = .vMetricL)   // "84%" with % at 60 %
ScoreRingLabel(_ title: LocalizedStringKey)           // "SLEEP ›"
MetricRangeSlider(range: ClosedRange<Double>, usual: ClosedRange<Double>, value: Double, tint: Color,
                  minLabel: String, maxLabel: String)
TintedMetricCard<Trailing: View>(metric: MetricKind, title: LocalizedStringKey, status: LocalizedStringKey, statusColor: Color,
                  value: String, unit: String, @ViewBuilder trailing: () -> Trailing)
BaselineRow(icon: String, tint: Color, label: LocalizedStringKey, baselineText: String, value: String, unit: String,
            delta: BaselineRow.Delta?)        // Delta(text: String, direction: .up/.down/.flat, color: Color)
GlassCard<Content: View>(padding: CGFloat = 16, radius: CGFloat = Theme.Radius.card, @ViewBuilder content: () -> Content)
GlowButton(_ title: LocalizedStringKey, action: () -> Void)
HoldToConfirmButton(_ title: LocalizedStringKey, duration: Double = 1.2, onComplete: () -> Void)
PillButton(_ title: LocalizedStringKey, systemImage: String? = nil, action: () -> Void)
DatePill(date: Date, isToday: Bool, canGoBack: Bool, onPrevious: () -> Void, onNext: () -> Void)
StatusChip(_ text: LocalizedStringKey, color: Color)
SceneHeader(timeOfDay: TimeOfDay, band: Band?, enabled: Bool = true)     // full-bleed, height ~392, fades into Theme.night
VitalityOrb(value: Int?, band: Band?, state: VitalityOrb.State = .alive, size: CGFloat = 60)   // State: .alive, .dim, .calibrating
Hypnogram(segments: [SleepStageSegment], start: Date, end: Date)
ZoneBars(minutes: [Int: Double], bounds: [Int: ClosedRange<Int>])          // zones 1…5
SparkLine(values: [Double], tint: Color, highlightLast: Bool = true)
ChartTooltipPill(_ text: String)
ConversationLine(_ text: LocalizedStringKey, isPast: Bool)
RollingNumber(value: Int, font: Font, gradient: Bool = true)
MilestoneStone(kind: MilestoneKind, unlocked: Bool, size: CGFloat = 96)
SectionHeader(_ title: LocalizedStringKey, trailing: LocalizedStringKey? = nil, action: (() -> Void)? = nil)
EmptyStateView(title: LocalizedStringKey, message: LocalizedStringKey, primaryTitle: LocalizedStringKey, primary: () -> Void,
               secondaryTitle: LocalizedStringKey?, secondary: (() -> Void)?)
SkeletonCard(height: CGFloat)        // shimmer placeholder (no spinners anywhere)
GlassTabBar(selection: Binding<AppTab>)   // floating pill, 64 tall
AvatarButton(initials: String, action: () -> Void)
NavHeader(title: LocalizedStringKey, subtitle: String?, onBack: () -> Void)   // custom nav: glass back circle + centred title
SegmentedPills<T: Hashable>(options: [(T, LocalizedStringKey)], selection: Binding<T>)
IconChip(systemName: String, tint: Color, size: CGFloat = 36)
```
`enum AppTab: Hashable { case today, vitals, trends }` lives in `Vital/DesignSystem/Components/GlassTabBar.swift`.
View modifiers (C, `Vital/DesignSystem/Modifiers.swift`): `.glassCard(radius:)`, `.pressable()` (snappy 0.25, scale 0.97), `.vScreenBackground()` (night + teal glow), `.vDeepBackground()` (deep night + teal bloom, always dark), `.tabBarFade()`.
Motion (C, `Motion.swift`): `Animation.vPress`, `.vRing`, `.vSheet`, `.vLine`. Haptics: use `.sensoryFeedback` directly.
`Vital/Art/`: `SceneView(timeOfDay:band:colorScheme:)` Canvas port of `scripts/gen_art.py`, `VitalityOrbArt`, `MilestoneStoneView`. `Vital/Features/Gallery/ComponentGallery.swift`: `struct ComponentGallery: View`.

## 3. VitalCore API (Agent A implements; everyone consumes)

Already written (read them): `Models.swift` (Band, MetricKind, SleepStage, SleepSample, SleepStageSegment, NightSleep, HeartSample, SourcedValue, WorkoutKind, WorkoutSummary, DaySummary, ProfileInputs), `Statistics.swift` (Stats, Calibration, Baseline). Add:

```swift
public enum TimeOfDay: String, Sendable, Codable, CaseIterable { case dawn, day, dusk, night
  public init(date: Date, calendar: Calendar) }      // dawn 05:00–08:59, day 09:00–16:59, dusk 17:00–20:29, else night
public enum DayMath {
  public static func startOfDay(_ date: Date, calendar: Calendar) -> Date
  public static func adding(days: Int, to date: Date, calendar: Calendar) -> Date
  public static func days(from: Date, to: Date, calendar: Calendar) -> [Date]      // inclusive, start-of-day dates
  public static func nightWindow(forWakeDay day: Date, calendar: Calendar) -> DateInterval   // 18:00 prev → 14:00
  public static func minutesSinceMidnight(_ date: Date, calendar: Calendar) -> Double
}
public enum SleepAssembler {
  public static func night(forWakeDay day: Date, samples: [SleepSample], preferredSourceID: String?, calendar: Calendar) -> NightSleep?
  public static func nights(from samples: [SleepSample], preferredSourceID: String?, calendar: Calendar) -> [NightSleep]  // one per wake day, sorted
}
public enum SleepNeed { public static func minutes(override: Double?, previousDayEffort: Int?, recentNights: [NightSleep]) -> Double }
public struct SleepResult: Sendable, Hashable { public var score: Int; public var band: Band; public var durationScore: Int; public var efficiencyScore: Int
  public var consistencyScore: Int?; public var restorativeScore: Int?; public var interruptionScore: Int; public var stagesAvailable: Bool
  public var needMinutes: Double; public var debtMinutes: Double; public var consistencyPercent: Int? }
public enum SleepScorer { public static func score(night: NightSleep, needMinutes: Double, recentNights: [NightSleep], calendar: Calendar) -> SleepResult? }
public struct RecoveryContributor: Sendable, Hashable { public var metric: MetricKind; public var value: Double; public var baseline: Baseline?; public var z: Double }
public struct RecoveryResult: Sendable, Hashable { public var score: Int; public var band: Band; public var contributors: [RecoveryContributor] }
public enum RecoveryScorer { public static func score(hrv: SourcedValue?, hrvHistory: [SourcedValue], restingHR: Double?, restingHRHistory: [Double],
     sleepScore: Int?, respiratoryRate: Double?, respiratoryHistory: [Double]) -> RecoveryResult? }   // nil when HRV and RHR both missing
public struct HeartRateZones: Sendable, Hashable { public var resting: Double; public var max: Double
  public init(resting: Double, max: Double); public func zone(for bpm: Double) -> Int?; public func bounds(_ zone: Int) -> ClosedRange<Int> }
public enum MaxHeartRate { public static func estimate(observedDailyMaxima: [Double], age: Int?) -> Double }
public struct EffortResult: Sendable, Hashable { public var score: Int /*0–100*/; public var trimp: Double; public var zoneMinutes: [Int: Double]; public var estimatedFromMovement: Bool }
public struct WorkoutEffort: Sendable, Hashable, Identifiable { public var workout: WorkoutSummary; public var effort: Int; public var id: String { workout.id } }
public enum EffortScorer {
  public static func score(heartSamples: [HeartSample], zones: HeartRateZones) -> EffortResult
  public static func scoreFromMovement(activeEnergy: Double?, baseline: Baseline?) -> EffortResult
  public static func workoutEffort(_ workout: WorkoutSummary, heartSamples: [HeartSample], zones: HeartRateZones) -> WorkoutEffort
  public static func suggestedRange(for band: Band) -> ClosedRange<Int>   // thriving 60…85, steady 40…65, low 15…40
}
public struct HealthMonitorItem: Sendable, Hashable, Identifiable { public var metric: MetricKind; public var value: Double; public var baseline: Baseline?
  public var isWithin: Bool; public var consecutiveOutsideDays: Int; public var id: MetricKind { metric } }
public struct HealthMonitorResult: Sendable, Hashable { public var items: [HealthMonitorItem]; public var withinCount: Int; public var total: Int
  public var unavailable: [MetricKind]; public var showsDoctorNote: Bool /* any item outside ≥3 days */ }
public enum HealthMonitor { public static func evaluate(day: Date, days: [DaySummary], calendar: Calendar) -> HealthMonitorResult }  // wrist temp: within ±0.5 °C of baseline median
public enum StressLevel: String, Sendable, Codable, CaseIterable { case calm, balanced, elevated, high }
public struct StressReading: Sendable, Hashable { public var hourStart: Date; public var level: StressLevel }
public struct StressResult: Sendable, Hashable { public var readings: [StressReading]; public var current: StressLevel; public var lastReading: Date }
public enum StressScorer { public static func evaluate(heartSamples: [HeartSample], restingHR: Double?, workouts: [WorkoutSummary], calendar: Calendar) -> StressResult? }
public enum VitalityScorer { public static func score(sleepScores: [Int], recoveryScores: [Int], dailySteps: [Double], vo2Max: Double?, age: Int?) -> Int? }
public struct BedtimeSuggestion: Sendable, Hashable { public var bedtimeMinutes: Int; public var usualWakeMinutes: Int; public var needMinutes: Int }  // minutes since midnight 0..<1440
public enum BedtimePlanner { public static func suggest(recentNights: [NightSleep], needMinutes: Double, calendar: Calendar) -> BedtimeSuggestion? }
public enum MilestoneKind: String, Sendable, Codable, CaseIterable, Identifiable { case firstNight, sevenBedtimes, thirtyDays, thrivingWeek, hundredKSteps, hrvHigh; public var id: String { rawValue } }
public struct MilestoneProgress: Sendable, Hashable { public var kind: MilestoneKind; public var fraction: Double; public var best: Double?; public var target: Double }
public enum MilestoneEvaluator {
  public static func evaluate(nights: [NightSleep], days: [DaySummary], recoveryScores: [Date: Int], alreadyUnlocked: Set<MilestoneKind>, calendar: Calendar) -> [MilestoneKind: Date]   // only NEW unlocks, with the date achieved
  public static func progress(_ kind: MilestoneKind, nights: [NightSleep], days: [DaySummary], recoveryScores: [Date: Int], calendar: Calendar) -> MilestoneProgress
}
public struct Insight: Sendable, Hashable, Identifiable { public var id: String; public var headline: String; public var body: String }
public enum InsightSlot: String, Sendable { case dailyHeadline, recoveryDetail, sleepDetail, effortDetail, trendsStory, nightPending, calibrating }
public struct InsightContext: Sendable, Hashable { /* all optional fields the templates use: name, recovery, recoveryBand, sleep, sleepBand,
   effort, suggestedEffort (ClosedRange<Int>?), hrv, hrvBaseline, rhr, rhrBaseline, resp, asleepMinutes, needMinutes, bedtimeMinutes,
   consistentBedtimeStreak, outsideMetrics [MetricKind], outsideDays, trendDirection (.up/.down/.flat for recovery 7-day), steps, stepsBaseline,
   nightsRemaining, … */ public init(...) with defaults nil }
public enum InsightLibrary { public static let templates: [InsightTemplate] }     // ≥ 60 original templates
public enum InsightSelector { public static func pick(_ slot: InsightSlot, context: InsightContext, date: Date, calendar: Calendar) -> Insight }  // deterministic per date, no "{" leaks
public enum VitalFormat {   // locale-free
  public static func duration(minutes: Double) -> String        // "7h 42m", "45m"
  public static func clock(minutesSinceMidnight: Int) -> String  // "22:40"
  public static func signed(_ value: Double, digits: Int = 0) -> String   // "+8", "−3" (U+2212)
  public static func number(_ value: Double, digits: Int = 0) -> String   // grouping "12,486"
}
public struct MetricPoint: Sendable, Hashable, Codable { public var day: Date; public var value: Double }
public struct DailyScores: Sendable, Hashable, Codable { public var day: Date; public var sleep: Int?; public var recovery: Int?; public var effort: Int? }
public struct EngineInput: Sendable { public var day: Date; public var days: [DaySummary] /*≥ 90 days of history incl. day*/; public var nights: [NightSleep]
  public var heartSamples: [HeartSample] /* the day only */; public var workouts: [WorkoutSummary] /* the day only */
  public var previousDayEffort: Int?; public var recentRecovery: [Date: Int]; public var profile: ProfileInputs; public var now: Date; public init(...) }
public struct DailyReport: Sendable, Hashable { public var day: Date; public var calibration: Calibration; public var nightPending: Bool
  public var night: NightSleep?; public var sleep: SleepResult?; public var recovery: RecoveryResult?; public var effort: EffortResult
  public var suggestedEffort: ClosedRange<Int>?; public var workouts: [WorkoutEffort]; public var healthMonitor: HealthMonitorResult
  public var stress: StressResult?; public var bedtime: BedtimeSuggestion?; public var headline: Insight; public var summary: DaySummary?
  public var scores: DailyScores; public var timeOfDay: TimeOfDay }
public enum DailyEngine { public static func report(_ input: EngineInput, calendar: Calendar) -> DailyReport }
public enum AreaKind: String, Sendable, CaseIterable { case sleepHealth, heartHealth, activity }
public struct AreaScore: Sendable, Hashable, Identifiable { public var kind: AreaKind; public var avg30: Int; public var avg60: Int; public var baseline: Int
  public var band: Band; public var supportingText: String; public var id: AreaKind { kind } }
public struct TrendsReport: Sendable, Hashable { public var vitality: Int?; public var areas: [AreaScore]; public var story: Insight
  public var sleep30: Int?; public var recovery30: Int?; public var effort30: Int? }
public enum TrendsEngine { public static func report(endingOn day: Date, scores: [DailyScores], days: [DaySummary], nights: [NightSleep], profile: ProfileInputs, calendar: Calendar) -> TrendsReport }
public struct DemoDataGenerator: Sendable {
  public init(seed: UInt64 = 42, endDay: Date, dayCount: Int = 400, calendar: Calendar)
  public var personName: String   // "Jordan"
  public func summary(for day: Date) -> DaySummary?
  public func sleepSamples(forWakeDay day: Date) -> [SleepSample]
  public func heartSamples(for day: Date) -> [HeartSample]
  public func workouts(for day: Date) -> [WorkoutSummary]
}
```

## 4. App layer API (Agent D implements; E/F/G/H consume)

```swift
// Vital/App/AppServices.swift
@Observable final class AppServices {
  let repository: HealthRepository
  let settings: AppSettings
  let entitlements: EntitlementManager      // type owned by E (Vital/Store/EntitlementManager.swift)
  var selectedDay: Date                     // start of day; Today/Vitals date pill
  var isDemoMode: Bool { get }
  static let shared: AppServices
  static func preview(band: Band = .thriving, timeOfDay: TimeOfDay = .dawn) -> AppServices   // demo data, entitled
}
// inject: .environment(services)   read: @Environment(AppServices.self) private var services

// Vital/App/AppSettings.swift
enum AppearanceMode: String, CaseIterable, Codable { case dark, light, system }
enum UnitsMode: String, CaseIterable, Codable { case auto, metric, imperial }
@Observable final class AppSettings {
  var appearance: AppearanceMode        // stored in UserDefaults "appearance", mirrored to App Group
  var scenesEnabled: Bool
  var units: UnitsMode
  var appIcon: String?                  // nil = default, "AppIconNight", "AppIconMono"
  var morningNotification: Bool; var bedtimeNotification: Bool; var weeklyRecap: Bool
  var hasCompletedOnboarding: Bool
  var hasSeenDownsell: Bool
  var profile: ProfileInputs            // name, birth year, sleep need override, preferred sleep source (persisted via SwiftData UserProfile)
  var goals: [String]                   // onboarding picks ("sleep","recovery","heart","activity","stress","all")
  var wearable: String?                 // onboarding pick
  var trackingSince: Date?
  var preferredColorScheme: ColorScheme? { get }   // nil for .system
  // DEBUG overrides (nil in release)
  var forcedTimeOfDay: TimeOfDay?; var forcedBand: Band?
}

// Vital/Data/HealthRepository.swift
@Observable final class HealthRepository {
  var isLoading: Bool
  var lastUpdated: Date?
  var authorizationRequested: Bool
  var hasAnyData: Bool                  // false → empty state on Today
  func requestAuthorization() async     // real HealthKit sheet (no-op in demo)
  func refresh() async                  // re-query today, recompute, write widget snapshot
  func report(for day: Date) async -> DailyReport
  func trends(endingOn day: Date) async -> TrendsReport
  func scoreHistory(days: Int, endingOn day: Date) async -> [DailyScores]     // oldest first
  func series(_ metric: MetricKind, days: Int, endingOn day: Date) async -> [MetricPoint]   // oldest first, days without data omitted
  func baseline(_ metric: MetricKind, on day: Date) async -> Baseline?
  func sourceName(for metric: MetricKind) async -> String?          // "Apple Watch"
  func nights(days: Int, endingOn day: Date) async -> [NightSleep]
  func lifetimeTotals() async -> LifetimeTotals
  func milestones() async -> [MilestoneState]
  func sleepSources() async -> [(id: String, name: String)]
  func enableDemoMode(_ on: Bool) async
}
nonisolated struct LifetimeTotals: Sendable { var nights: Int; var steps: Double; var since: Date? }
nonisolated struct MilestoneState: Sendable, Identifiable { var kind: MilestoneKind; var unlockedOn: Date?; var progress: MilestoneProgress; var id: MilestoneKind { kind } }

// Vital/Shared/WidgetSnapshot.swift   (compiled into app AND widget)
nonisolated struct WidgetSnapshot: Codable, Sendable {
  var date: Date; var sleep: Int?; var recovery: Int?; var effort: Int?; var band: String? /* Band.rawValue */
  var headline: String; var hrv: Double?; var restingHR: Double?; var appearance: String /* AppearanceMode raw */; var updatedAt: Date
  static let placeholder: WidgetSnapshot
}
nonisolated enum WidgetSnapshotStore { static func write(_ s: WidgetSnapshot) throws; static func read() -> WidgetSnapshot? }   // JSON in App Group container, file protection .completeUntilFirstUserAuthentication
// Vital/App/AppGroup.swift (B): enum AppGroup { static let identifier: String }  — reads "AppGroupIdentifier" from Info.plist (set from project.yml variable), so the ID is defined once.

// Vital/Notifications/NotificationScheduler.swift (D)
final class NotificationScheduler { static let shared: NotificationScheduler
  func requestPermission() async -> Bool
  func reschedule(settings: AppSettings, report: DailyReport?) async }
```
Navigation: `MainTabView` (D) hosts three `NavigationStack`s with `.toolbar(.hidden, for: .navigationBar)` and a custom `GlassTabBar`. Pushes use `navigationDestination(for: Route.self)`:
```swift
// Vital/App/Route.swift (D)
enum Route: Hashable { case recovery(Date), sleep(Date), effort(Date), metric(MetricKind, Date), healthMonitor(Date) }
```
D's `MainTabView` maps routes to: `RecoveryDetailView(day:)`, `SleepDetailView(day:)`, `EffortDetailView(day:)` (F); `MetricDetailView(metric:day:)`, `HealthMonitorView(day:)` (G). Tab roots: `TodayView()` (F), `VitalsView()` (G), `TrendsView()` (G). Settings sheet: `SettingsView()` (E), presented by tab roots via `@Environment(AppServices.self)` → they call `services.showSettings = true`; add `var showSettings: Bool` to AppServices; MainTabView presents `.sheet(isPresented:)`.
Root (D, `RootView`): `if !settings.hasCompletedOnboarding → OnboardingFlow(onFinish:)` (E) `else if !entitlements.isEntitled → PaywallView()` (E) `else MainTabView()`. Onboarding ends by setting `settings.hasCompletedOnboarding = true` (paywall then shows automatically).
Morning reveal (F): `MorningRevealOverlay(report:onDone:)` shown by `TodayView` once per day (F decides, store last-shown day in `@AppStorage("lastRevealDay")`).

```swift
// Vital/Store/EntitlementManager.swift (E)
@Observable final class EntitlementManager {
  var isEntitled: Bool
  var products: [Product]
  var renewalDate: Date?; var activePlanName: String?
  func start()                 // starts Transaction.updates listener + checks currentEntitlements; called by D at launch before UI
  func loadProducts() async
  func purchase(_ product: Product) async throws -> Bool
  func restore() async
  #if DEBUG func grantDebugEntitlement() #endif
}
enum ProductID { static let annual = "vital.pro.annual"; static let monthly = "vital.pro.monthly"; static let annualOffer = "vital.pro.annual.offer"; static let all: [String] }
```

## 5. Preview support
D provides `Vital/App/PreviewSupport.swift`: `extension View { func previewServices(band: Band = .thriving, timeOfDay: TimeOfDay = .dawn, scheme: ColorScheme = .dark) -> some View }` which injects `AppServices.preview(...)` and `.preferredColorScheme(scheme)`. Previews: `#Preview("Dark") { TodayView().previewServices() }`.
