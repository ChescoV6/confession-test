import Foundation
import Observation

enum AppRoute: Hashable, Sendable {
    case examination
    case lastConfession
    case guide
    case settings
    case help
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
    var guideStepIndex: Int = 0

    var simpleStage: SimpleStage = .sins
    var simpleSelectedSins: Set<SimpleSin> = []
    var simpleSomethingElse: String = ""
    var simpleLastConfession: SimpleLastConfession?
    var simpleGuideStepIndex: Int = 0
    var isSimpleModeFinished = false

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
            return "Bless me, Father, for I have sinned. I don't remember when my last confession was."
        case .first:
            return "Bless me, Father, for I have sinned. This is my first confession."
        case .duration:
            let amount = durationAmount ?? 1
            let unit = lastConfessionUnit ?? .weeks
            return "Bless me, Father, for I have sinned. It has been \(unit.formatted(amount: amount)) since my last confession."
        }
    }

    var simpleTrimmedSomethingElse: String {
        simpleSomethingElse.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var simpleHasInput: Bool {
        !simpleSelectedSins.isEmpty || !simpleTrimmedSomethingElse.isEmpty
    }

    var simpleSelectedSinsInOrder: [SimpleSin] {
        SimpleSin.allCases.filter { simpleSelectedSins.contains($0) }
    }

    var simpleConfessionLine: String {
        let choice = simpleLastConfession ?? .dontKnow
        return "Bless me, Father, for I have sinned. \(choice.sentence)"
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

    func toggleSimpleSin(_ sin: SimpleSin) {
        if simpleSelectedSins.contains(sin) {
            simpleSelectedSins.remove(sin)
        } else {
            simpleSelectedSins.insert(sin)
        }
    }

    func showGuide(defaultPrayer: PrayerOption) {
        guard canShowGuide else {
            return
        }
        prayerChoice = defaultPrayer
        guideStepIndex = 0
        path.append(.guide)
    }

    func finish() {
        resetAll()
    }

    func finishSimpleMode() {
        resetAll()
        isSimpleModeFinished = true
    }

    func resetSimpleFlow() {
        simpleStage = .sins
        simpleSelectedSins.removeAll()
        simpleSomethingElse = ""
        simpleLastConfession = nil
        simpleGuideStepIndex = 0
    }

    func resetAll() {
        path.removeAll()
        selectedIDs.removeAll()
        somethingElse = ""
        lastConfessionKind = .duration
        lastConfessionAmount = ""
        lastConfessionUnit = .weeks
        prayerChoice = .actOfContrition
        guideStepIndex = 0
        resetSimpleFlow()
    }
}
