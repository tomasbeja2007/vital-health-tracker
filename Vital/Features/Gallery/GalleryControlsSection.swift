import SwiftUI

struct GalleryControlsSection: View {
    @State private var day = Date.now
    @State private var range = 30
    @State private var tab = AppTab.today
    @State private var holds = 0

    private var isToday: Bool { Calendar.current.isDateInToday(day) }

    var body: some View {
        GallerySection("Controls") {
            GlowButton("Continue") {}
            HoldToConfirmButton("Hold to begin") { holds += 1 }
            GalleryCaption("Held to completion \(holds) times.")
            GlowButton("Unavailable") {}.disabled(true)
            HStack(spacing: 12) {
                PillButton("Restore") {}
                PillButton("Why 78%?", systemImage: "chevron.right") {}
            }
            HStack(spacing: 12) {
                AvatarButton(initials: "JL") {}
                DatePill(date: day, isToday: isToday, canGoBack: true,
                         onPrevious: { shift(-1) }, onNext: { shift(1) })
            }
            SegmentedPills(options: [(7, "7D"), (30, "30D"), (90, "90D"), (365, "1Y")], selection: $range)
            NavHeader(title: "Recovery", subtitle: "Tue, Mar 10") {}
            SectionHeader("What shaped it", trailing: "vs your 30 days")
            SectionHeader("Milestones", trailing: "See all") {}
            HStack {
                Spacer()
                ChartTooltipPill("62 ms · Mar 10")
                Spacer()
            }
            GlassTabBar(selection: $tab)
                .frame(maxWidth: .infinity)
        }
    }

    private func shift(_ days: Int) {
        day = Calendar.current.date(byAdding: .day, value: days, to: day) ?? day
    }
}
