import SwiftUI
import VitalCore

extension View {
    /// Injects demo-data `AppServices` (entitled, in-memory store) and a colour scheme for `#Preview`s:
    /// `#Preview("Dark") { TodayView().previewServices() }`.
    func previewServices(band: Band = .thriving, timeOfDay: TimeOfDay = .dawn, scheme: ColorScheme = .dark) -> some View {
        let services = AppServices.preview(band: band, timeOfDay: timeOfDay)
        return self
            .environment(services)
            .modelContainer(services.modelContainer)
            .preferredColorScheme(scheme)
    }
}
