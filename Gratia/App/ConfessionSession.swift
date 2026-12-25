import CoreGraphics
import Foundation
import Observation

enum AppRoute: Hashable, Sendable {
    case examination
    case lastConfession
    case guide
}

enum GuideTextSizing {
    static let scales: [CGFloat] = [0.85, 1.0, 1.15, 1.3, 1.45, 1.6]
    static let defaultStep = 1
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
    var guideTextScaleStep: Int = GuideTextSizing.defaultStep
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

    var currentTextScale: CGFloat {
        let index = min(max(guideTextScaleStep, 0), GuideTextSizing.scales.count - 1)
        return GuideTextSizing.scales[index]
    }

    var canDecreaseTextSize: Bool {
        guideTextScaleStep > 0
    }

    var canIncreaseTextSize: Bool {
        guideTextScaleStep < GuideTextSizing.scales.count - 1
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

    func showGuide() {
        guard canShowGuide else {
            return
        }
        path.append(.guide)
    }

    func decreaseTextSize() {
        guideTextScaleStep = max(0, guideTextScaleStep - 1)
    }

    func increaseTextSize() {
        guideTextScaleStep = min(GuideTextSizing.scales.count - 1, guideTextScaleStep + 1)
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
        guideTextScaleStep = GuideTextSizing.defaultStep
        isShowingHowItWorks = false
    }
}
