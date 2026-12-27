import Foundation

enum PrayerOption: String, CaseIterable, Identifiable, Hashable, Sendable {
    case actOfContrition
    case myOwnWords

    var id: Self { self }

    var title: String {
        switch self {
        case .actOfContrition:
            return "Act of Contrition"
        case .myOwnWords:
            return "My own words"
        }
    }

    var prayerText: PrayerText? {
        switch self {
        case .actOfContrition:
            return Prayers.actOfContrition
        case .myOwnWords:
            return nil
        }
    }
}
