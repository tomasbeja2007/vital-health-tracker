# Vital: Health Tracker

An iPhone wellness app (iOS 26+, SwiftUI) that turns Apple Health data into daily Sleep, Recovery and Effort scores. It only reads Health data, and everything stays on the device.

## Run it
1. Install Xcode 26 or later.
2. Open **`Vital.xcodeproj`**.
3. Pick an iPhone Simulator and press **⌘R**.

The scheme opens straight into the app with generated demo data, because the Simulator has no Health data. For a real iPhone, signing, StoreKit testing and likely first-build fixes, see [FIRST_BUILD.md](FIRST_BUILD.md).

## Layout
- `Vital/`: app (SwiftUI, SwiftData, HealthKit, StoreKit 2)
- `VitalWidgets/`: Home and Lock Screen widgets
- `Packages/VitalCore/`: scoring logic (Foundation only). Run its tests with `cd Packages/VitalCore && swift test`.
- `project.yml`: XcodeGen spec that `Vital.xcodeproj` is generated from
- `mockups/`, `art/`: approved visual spec
