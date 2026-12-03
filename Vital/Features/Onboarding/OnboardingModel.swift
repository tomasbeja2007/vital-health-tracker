import SwiftUI
import Observation

enum OnboardingStep: Int, CaseIterable, Hashable {
    case welcome, name, goals, wearable, health, reading, reveal, summary, notifications, begin
}

/// One entry in the conversation: a prompt from the app or an answer from the user.
struct OnboardingLine: Identifiable {
    enum Kind { case prompt(LocalizedStringKey), answer(String) }
    let id: Int
    let kind: Kind
}

struct ChoiceOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let systemImage: String
}

enum OnboardingOptions {
    static var goals: [ChoiceOption] {
        [
            ChoiceOption(id: "sleep", title: String(localized: "Sleep"), systemImage: "moon.fill"),
            ChoiceOption(id: "recovery", title: String(localized: "Recovery"), systemImage: "leaf"),
            ChoiceOption(id: "heart", title: String(localized: "Heart health"), systemImage: "heart"),
            ChoiceOption(id: "activity", title: String(localized: "Daily activity"), systemImage: "figure.walk"),
            ChoiceOption(id: "stress", title: String(localized: "Stress"), systemImage: "gauge.with.dots.needle.33percent"),
            ChoiceOption(id: "all", title: String(localized: "All of it"), systemImage: "sparkles"),
        ]
    }

    static var wearables: [ChoiceOption] {
        [
            ChoiceOption(id: "appleWatch", title: String(localized: "Apple Watch"), systemImage: "applewatch"),
            ChoiceOption(id: "oura", title: String(localized: "Oura"), systemImage: "circle.circle"),
            ChoiceOption(id: "whoop", title: String(localized: "Whoop"), systemImage: "waveform.path.ecg"),
            ChoiceOption(id: "other", title: String(localized: "Another wearable"), systemImage: "sensor"),
            ChoiceOption(id: "none", title: String(localized: "Nothing yet"), systemImage: "iphone"),
        ]
    }
}

/// State of the conversational onboarding. Steps advance with `go(_:)`, which also writes the next line.
@Observable
final class OnboardingModel {
    var step: OnboardingStep = .welcome
    private(set) var lines: [OnboardingLine] = []
    var name = ""
    var goals: Set<String> = []
    var wearable: String?
    var totals: LifetimeTotals?
    private(set) var lineCount = 0

    init() {
        say("Your body keeps a quiet record of everything.")
    }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var visibleLines: [OnboardingLine] { Array(lines.suffix(4)) }
    var hasRichHistory: Bool { (totals?.nights ?? 0) >= 4 }

    /// Goals in the order they are offered, so the Vitals tab can order its cards by them.
    var orderedGoals: [String] {
        OnboardingOptions.goals.map(\.id).filter { goals.contains($0) }
    }

    func toggleGoal(_ id: String) {
        if goals.contains(id) {
            goals.remove(id)
        } else if id == "all" {
            goals = ["all"]
        } else {
            goals.remove("all")
            goals.insert(id)
        }
    }

    func continueWelcome() {
        if lines.count < 2 {
            say("Let's make it beautiful.")
        } else {
            go(.name)
        }
    }

    func go(_ next: OnboardingStep) {
        switch next {
        case .welcome:
            break
        case .name:
            say("First, what should I call you?")
        case .goals:
            if trimmedName.isEmpty {
                say("What would you like to understand better?")
            } else {
                answer(trimmedName)
                say("Nice to meet you, \(trimmedName). What would you like to understand better?")
            }
        case .wearable:
            let picked = OnboardingOptions.goals.filter { goals.contains($0.id) }.map(\.title)
            if !picked.isEmpty { answer(picked.formatted(.list(type: .and))) }
            say("What do you wear to bed?")
        case .health:
            restart("\(Brand.name) only reads. Nothing ever leaves your iPhone.")
        case .reading:
            restart("Reading your history…")
        case .reveal:
            lines.removeAll()
        case .summary:
            restart("Here's what's waiting for you.")
        case .notifications:
            restart("Would you like a gentle check-in, morning and night?")
        case .begin:
            restart("Your first morning starts here.")
        }
        step = next
    }

    private func say(_ text: LocalizedStringKey) {
        lines.append(OnboardingLine(id: lineCount, kind: .prompt(text)))
        lineCount += 1
    }

    private func answer(_ text: String) {
        lines.append(OnboardingLine(id: lineCount, kind: .answer(text)))
        lineCount += 1
    }

    private func restart(_ text: LocalizedStringKey) {
        lines.removeAll()
        say(text)
    }
}
