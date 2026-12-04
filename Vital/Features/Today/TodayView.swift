import SwiftUI
import VitalCore

/// Today tab root: rings, headline, tiles, timeline and the 7-day strip on the plain page background.
struct TodayView: View {
    @Environment(AppServices.self) private var services
    @State private var model = TodayModel()
    @State private var refreshTick = 0
    @State private var showWhy = false
    @State private var revealing: DailyReport?
    @AppStorage("lastRevealDay") private var lastRevealDay = ""

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    TodayHero(model: model, topInset: proxy.safeAreaInsets.top, height: heroHeight(proxy))
                    TodayBody(model: model, onWhy: { showWhy = true })
                        .padding(.horizontal, Theme.margin)
                        .padding(.top, Theme.Space.s)
                }
                .padding(.bottom, Theme.Space.xl)
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
            .refreshable {
                await services.repository.refresh()
                refreshTick += 1
            }
        }
        .background(Theme.night.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task(id: TodayModel.key(services)) {
            await model.load(services)
            presentRevealIfNeeded()
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.5), trigger: refreshTick)
        .sheet(isPresented: $showWhy) {
            if let recovery = model.ringReport?.recovery {
                TodayWhySheet(recovery: recovery)
            }
        }
        .overlay {
            if let report = revealing {
                MorningRevealOverlay(report: report, onDone: finishReveal)
                    .transition(.opacity)
            }
        }
        .onChange(of: revealing != nil) { _, showing in services.hidesTabBar = showing }
        .onDisappear { services.hidesTabBar = false }
    }

    private func heroHeight(_ proxy: GeometryProxy) -> CGFloat {
        let full = proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
        return min(max(full * 0.46, 340), 440)
    }

    private func presentRevealIfNeeded() {
        let calendar = Calendar.current
        guard let report = model.report, model.hasRevealableScores,
              calendar.isDateInToday(services.selectedDay),
              calendar.isDate(report.day, inSameDayAs: services.selectedDay) else { return }
        let key = TodayFormat.dayKey(report.day, calendar: calendar)
        guard lastRevealDay != key else { return }
        lastRevealDay = key
        withAnimation(.easeOut(duration: 0.25)) { revealing = report }
    }

    private func finishReveal() {
        withAnimation(.easeOut(duration: 0.25)) { revealing = nil }
    }
}

/// Everything below the hero, switched on the model's state.
struct TodayBody: View {
    let model: TodayModel
    let onWhy: () -> Void

    var body: some View {
        switch model.phase {
        case .loading:
            TodaySkeleton()
        case .empty:
            TodayEmptyState()
        case .ready:
            if let report = model.report {
                if let remaining = model.calibratingRemaining {
                    calibrating(report, remaining: remaining)
                } else {
                    ready(report)
                }
            } else {
                TodaySkeleton()
            }
        }
    }

    private func calibrating(_ report: DailyReport, remaining: Int) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.xl) {
            TodayCalibratingCard(remaining: remaining, insight: report.headline)
            if report.night != nil {
                VStack(alignment: .leading, spacing: Theme.Space.m) {
                    SectionHeader("Last night")
                    TodayTimeline(report: report, showsScores: false)
                }
            }
        }
    }

    private func ready(_ report: DailyReport) -> some View {
        let ringReport = model.ringReport ?? report
        return VStack(alignment: .leading, spacing: Theme.Space.xl) {
            VStack(spacing: Theme.Space.m) {
                if model.showsYesterday { TodayNightPendingNote() }
                TodayHeadlineCard(insight: report.headline,
                                  eyebrow: model.isEarlyEstimate ? "Early estimate" : nil,
                                  recoveryScore: ringReport.recovery?.score, onWhy: onWhy)
                TodayTiles(report: report)
            }
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                SectionHeader("Today's timeline")
                TodayTimeline(report: report)
            }
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                SectionHeader("Last 7 days")
                TodayTrendStrip(hrv: model.hrvPoints, rhr: model.rhrPoints,
                                hrvBaseline: model.hrvBaseline, rhrBaseline: model.rhrBaseline)
            }
        }
    }
}

#Preview("Dawn · Thriving · Dark") {
    NavigationStack { TodayView() }
        .previewServices(band: .thriving, timeOfDay: .dawn, scheme: .dark)
}

#Preview("Dawn · Thriving · Light") {
    NavigationStack { TodayView() }
        .previewServices(band: .thriving, timeOfDay: .dawn, scheme: .light)
}

#Preview("Night · Low · Dark") {
    NavigationStack { TodayView() }
        .previewServices(band: .low, timeOfDay: .night, scheme: .dark)
}

#Preview("Day · Steady · Light") {
    NavigationStack { TodayView() }
        .previewServices(band: .steady, timeOfDay: .day, scheme: .light)
}
