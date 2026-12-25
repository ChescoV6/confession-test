import Foundation

enum PrayerOption: String, CaseIterable, Identifiable, Hashable, Sendable {
    case prayerOfSorrow
    case revisedRiteOfPenance
    case actOfContrition
    case myOwnWords

    var id: Self { self }

    var title: String {
        switch self {
        case .prayerOfSorrow:
            return "Prayer of Sorrow"
        case .revisedRiteOfPenance:
            return "Revised Rite of Penance"
        case .actOfContrition:
            return "Act of Contrition"
        case .myOwnWords:
            return "My own words"
        }
    }

    var prayerText: String? {
        switch self {
        case .prayerOfSorrow:
            return Self.prayerOfSorrowText
        case .revisedRiteOfPenance:
            return Self.revisedRiteOfPenanceText
        case .actOfContrition:
            return Self.actOfContritionText
        case .myOwnWords:
            return nil
        }
    }

    static let prayerOfSorrowText = """
    Lord God,
    I trust in your goodness and mercy.
    I am sorry for all the wrong things that I have done.
    I am sorry for all the good things that I have not done.
    I want to love you with all my heart.
    """

    static let revisedRiteOfPenanceText = """
    My God, I am sorry for my sins with all my heart.
    In choosing to do wrong and failing to do good,
    I have sinned against you whom I should love above all things.
    I firmly intend, with your help, to do penance,
    to sin no more, and to avoid whatever leads me to sin.
    """

    static let actOfContritionText = """
    O my God, I am heartily sorry for having offended You.
    I detest all my sins because I dread the loss of heaven and the pains of hell,
    but most of all because they offend You, my God,
    Who are all good and deserving of my love.
    I firmly resolve, with the help of Your grace,
    to sin no more and to avoid the near occasions of sin.
    Amen.
    """
}
