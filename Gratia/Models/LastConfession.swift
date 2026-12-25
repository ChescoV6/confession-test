import Foundation

enum TimeUnit: String, CaseIterable, Identifiable, Hashable, Sendable {
    case days
    case weeks
    case months
    case years

    var id: Self { self }

    var title: String {
        switch self {
        case .days:
            return "days"
        case .weeks:
            return "weeks"
        case .months:
            return "months"
        case .years:
            return "years"
        }
    }

    func formatted(amount: Int) -> String {
        let noun: String
        switch self {
        case .days:
            noun = amount == 1 ? "day" : "days"
        case .weeks:
            noun = amount == 1 ? "week" : "weeks"
        case .months:
            noun = amount == 1 ? "month" : "months"
        case .years:
            noun = amount == 1 ? "year" : "years"
        }
        return "\(amount) \(noun)"
    }
}

enum LastConfessionKind: Hashable, Sendable {
    case duration
    case unknown
    case first
}
