import SwiftUI
import UIKit
import VitalCore

/// Skeleton matching the real layout (no spinners anywhere).
struct TodaySkeleton: View {
    var body: some View {
        VStack(spacing: Theme.Space.m) {
            SkeletonCard(height: 168)
            HStack(spacing: Theme.Space.m) {
                SkeletonCard(height: 132)
                SkeletonCard(height: 132)
            }
            SkeletonCard(height: 196)
                .padding(.top, Theme.Space.m)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Loading your day"))
    }
}

/// No Health data: explain, offer Settings, or explore with sample data.
struct TodayEmptyState: View {
    @Environment(AppServices.self) private var services
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: Theme.Space.xl) {
            EmptyStateView(
                title: "\(Brand.name) needs Apple Health to read your data.",
                message: "No data found yet. If you wear an Apple Watch or another wearable, check that Health access is on in Settings.",
                primaryTitle: "Open Settings",
                primary: openSettings,
                secondaryTitle: "Explore with sample data",
                secondary: exploreSample)
            TodayPrivacyNote()
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }

    private func exploreSample() {
        Task { await services.repository.enableDemoMode(true) }
    }
}

struct TodayPrivacyNote: View {
    var body: some View {
        GlassCard {
            HStack(alignment: .top, spacing: Theme.Space.m) {
                Image(systemName: "lock.shield")
                    .font(.vBody).fontWeight(.medium)
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityHidden(true)
                Text("\(Brand.name) only reads. Your health data stays on this iPhone, and nothing is uploaded.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
    }
}

/// "Your night is still being written" banner shown above the headline while sleep is pending.
struct TodayNightPendingNote: View {
    var body: some View {
        HStack(spacing: Theme.Space.s) {
            Image(systemName: "moon.zzz")
                .fontWeight(.medium)
                .foregroundStyle(Theme.sleep)
                .accessibilityHidden(true)
            Text("Your night is still being written. Rings show yesterday until it is.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Space.xs)
    }
}
