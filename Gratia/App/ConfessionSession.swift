import Foundation
import Observation

enum AppRoute: Hashable, Sendable {
    case examination
    case lastConfession
    case guide
    case settings
}

@MainActor
@Observable
final class ConfessionSession {
    var path: [AppRoute] = []
    var selectedIDs: Set<ExaminationItem.ID> = []
    var somethingElse: String = ""

    var lastConfessionKind: LastConfessionKind = .duration
    var lastConfessionAmount: String = ""
    var lastConfessionUnit: TimeUnit? = .weeks

    var prayerChoice: PrayerOption = .actOfContrition
    var isShowingHowItWorks = false

    var trimmedSomethingElse: String {
        somethingElse.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var selectedItems: [ExaminationItem] {
        ExaminationItem.all.filter { selectedIDs.contains($0.id) }
    }

    var hasExaminationInput: Bool {
        !selectedIDs.isEmpty || !trimmedSomethingElse.isEmpty
    }

    var canProceedToLastConfession: Bool {
        hasExaminationInput
    }

    var durationAmount: Int? {
        let trimmed = lastConfessionAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Int(trimmed), value > 0 else {
            return nil
        }
        return value
    }

    var canShowGuide: Bool {
        switch lastConfessionKind {
        case .duration:
            return durationAmount != nil
        case .unknown, .first:
            return true
        }
    }

    var lastConfessionSentence: String {
        switch lastConfessionKind {
        case .unknown:
            return "I don't remember when my last confession was."
        case .first:
            return "This is my first confession."
        case .duration:
            let amount = durationAmount ?? 1
            let unit = lastConfessionUnit ?? .weeks
            return "My last confession was \(unit.formatted(amount: amount)) ago."
        }
    }

    func toggleSelection(_ id: ExaminationItem.ID) {
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
    }

    func clearExamination() {
        selectedIDs.removeAll()
        somethingElse = ""
    }

    func showGuide(defaultPrayer: PrayerOption) {
        guard canShowGuide else {
            return
        }
        prayerChoice = defaultPrayer
        path.append(.guide)
    }

    func finish() {
        resetAll()
    }

    func resetAll() {
        path.removeAll()
        selectedIDs.removeAll()
        somethingElse = ""
        lastConfessionKind = .duration
        lastConfessionAmount = ""
        lastConfessionUnit = .weeks
        prayerChoice = .actOfContrition
        isShowingHowItWorks = false
    }
}
