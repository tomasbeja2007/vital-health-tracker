# Known risks

Anything not 100% certain to compile or behave, with file:line and the likely fix.

## Phase 1
- Mock-up typography is rendered with stand-in fonts on non-Apple machines (Inter, Roboto Condensed). On a Mac/iPhone the real SF Pro is used, so widths differ slightly; the SwiftUI app uses SF Pro natively.
- `mockups/shared.css` uses `:has()` and CSS `mask-composite` (glass rim, ring sizing): fine in current Safari/Chrome, may render plainly in older browsers. Mock-up only.

## H Widgets
- `VitalWidgets/Views/SnapshotEntry+Samples.swift:9-19` mutates `WidgetSnapshot.placeholder` fields (`date`, `updatedAt`, `recovery`, …). This assumes they are `var`, as CONTRACT §4 says. If D makes any of them `let`, build the sample with the memberwise init instead.
- `VitalWidgets/Views/WidgetStyle.swift:57-60` applies `.environment(\.colorScheme, …)` outside `.containerBackground(for: .widget)`. I expect the backdrop to inherit that scheme, but this isn't confirmed. If it keeps the system scheme, move the `SnapshotAppearance` modifier inside the content and backdrop separately.
- `VitalWidgets/VitalWidgets.swift`: the `Widget`/`WidgetBundle` structs rely on WidgetKit's protocols being `@MainActor` (they are in the iOS 17+ SDK), so they work with MainActor default isolation. If the compiler flags an isolated conformance, mark the four widget structs and the bundle `nonisolated`.
- `VitalWidgets/SnapshotProvider.swift:29,40`: completion parameters are written as `@escaping (Entry) -> Void`, the same as Xcode's template. If the SDK requirement is `@Sendable` and witness matching complains, add `@Sendable` to both.
- `VitalWidgets/Views/LockRecoveryView.swift`, `LockSummaryView.swift` use `.primary`/`.secondary`/`.tertiary` hierarchical styles, not Theme tokens. This is deliberate: the system draws Lock Screen widgets in vibrant mode, where dark light-mode tokens would vanish. `scripts/check_consistency.sh` may need to allow this for `VitalWidgets/Views/Lock*`.
- `VitalWidgets/Views/LockSummaryView.swift:12`: adds 10 pt horizontal padding for the `AccessoryWidgetBackground` plate. If the system also applies accessory content margins, the lines get narrower (they scale down to 0.8).
- `VitalWidgets/Views/WidgetStyle.swift:44`: the small widget labels use `.system(size:weight:)` at 9–11 pt (mock-up sizes) because Typography has no font that small. They don't scale with Dynamic Type. That's acceptable in a fixed-size widget.
