import Foundation

struct PrayerText: Hashable, Sendable {
    let latin: String
    let english: String?
}

struct BilingualSectionTitle: Hashable, Sendable {
    let english: String
    let latin: String?
}

enum Prayers {
    static let signOfTheCross = PrayerText(
        latin: "In nomine Patris, et Filii, et Spiritus Sancti. Amen.",
        english: "In the name of the Father, and of the Son, and of the Holy Ghost. Amen."
    )

    static let opening = PrayerText(
        latin: "Benedic mihi, Pater, quia peccavi.",
        english: nil
    )

    static let ourFather = PrayerText(
        latin: "Pater noster, qui es in caelis, sanctificetur nomen tuum. Adveniat regnum tuum. Fiat voluntas tua, sicut in caelo et in terra. Panem nostrum quotidianum da nobis hodie, et dimitte nobis debita nostra, sicut et nos dimittimus debitoribus nostris. Et ne nos inducas in tentationem, sed libera nos a malo. Amen.",
        english: "Our Father, Who art in heaven, hallowed be Thy name. Thy kingdom come. Thy will be done on earth as it is in heaven. Give us this day our daily bread, and forgive us our trespasses, as we forgive those who trespass against us. And lead us not into temptation, but deliver us from evil. Amen."
    )

    static let hailMary = PrayerText(
        latin: "Ave Maria, gratia plena, Dominus tecum. Benedicta tu in mulieribus, et benedictus fructus ventris tui, Iesus. Sancta Maria, Mater Dei, ora pro nobis peccatoribus, nunc et in hora mortis nostrae. Amen.",
        english: "Hail Mary, full of grace, the Lord is with thee. Blessed art thou among women, and blessed is the fruit of thy womb, Jesus. Holy Mary, Mother of God, pray for us sinners, now and at the hour of our death. Amen."
    )

    static let gloryBe = PrayerText(
        latin: "Gloria Patri, et Filio, et Spiritui Sancto. Sicut erat in principio, et nunc, et semper, et in saecula saeculorum. Amen.",
        english: "Glory be to the Father, and to the Son, and to the Holy Ghost. As it was in the beginning, is now, and ever shall be, world without end. Amen."
    )

    static let confiteor = PrayerText(
        latin: "Confiteor Deo omnipotenti, beatae Mariae semper Virgini, beato Michaeli Archangelo, beato Ioanni Baptistae, sanctis Apostolis Petro et Paulo, omnibus Sanctis, et tibi, pater: quia peccavi nimis cogitatione, verbo et opere: mea culpa, mea culpa, mea maxima culpa. Ideo precor beatam Mariam semper Virginem, beatum Michaelem Archangelum, beatum Ioannem Baptistam, sanctos Apostolos Petrum et Paulum, omnes Sanctos, et te, pater, orare pro me ad Dominum Deum nostrum. Amen.",
        english: "I confess to Almighty God, to blessed Mary ever Virgin, to blessed Michael the Archangel, to blessed John the Baptist, to the holy Apostles Peter and Paul, to all the Saints, and to you, Father, that I have sinned exceedingly in thought, word and deed: through my fault, through my fault, through my most grievous fault. Therefore I beseech blessed Mary ever Virgin, blessed Michael the Archangel, blessed John the Baptist, the holy Apostles Peter and Paul, all the Saints, and you, Father, to pray to the Lord our God for me. Amen."
    )

    static let actOfContrition = PrayerText(
        latin: "Deus meus, ex toto corde paenitet me omnium meorum peccatorum, eaque detestor, quia peccando, non solum poenas a te iuste statutas promeritus sum, sed praesertim quia offendi te, summum bonum, ac dignum qui super omnia diligaris. Ideo firmiter propono, adiuvante gratia tua, de cetero me non peccaturum peccandique occasiones proximas fugiturum. Amen.",
        english: "O my God, I am heartily sorry for having offended Thee, and I detest all my sins, because I dread the loss of heaven and the pains of hell; but most of all because they offend Thee, my God, Who art all good and deserving of all my love. I firmly resolve, with the help of Thy grace, to confess my sins, to do penance, and to amend my life. Amen."
    )

    static let absolution = PrayerText(
        latin: "Deinde ego te absolvo a peccatis tuis in nomine Patris, et Filii, et Spiritus Sancti. Amen.",
        english: "Then I absolve you from your sins in the name of the Father, and of the Son, and of the Holy Ghost. Amen."
    )

    static let simpleContrition = PrayerText(
        latin: "Domine Iesu, Fili Dei, miserere mei peccatoris.",
        english: "Lord Jesus, Son of God, have mercy on me, a sinner."
    )
}

enum GuideStep: Int, CaseIterable, Identifiable, Hashable, Sendable {
    case signOfTheCross
    case scriptureReading
    case confiteor
    case confession
    case penance
    case actOfContrition
    case absolution
    case afterConfession

    var id: Int { rawValue }
    var number: Int { rawValue + 1 }

    var title: BilingualSectionTitle {
        switch self {
        case .signOfTheCross:
            return BilingualSectionTitle(english: "Sign of the Cross", latin: "Signum Crucis")
        case .scriptureReading:
            return BilingualSectionTitle(english: "Scripture reading", latin: "Lectio Scripturae")
        case .confiteor:
            return BilingualSectionTitle(english: "Confiteor", latin: "Confiteor")
        case .confession:
            return BilingualSectionTitle(english: "Confession", latin: "Confessio")
        case .penance:
            return BilingualSectionTitle(english: "Penance", latin: "Paenitentia")
        case .actOfContrition:
            return BilingualSectionTitle(english: "Act of Contrition", latin: "Actus Contritionis")
        case .absolution:
            return BilingualSectionTitle(english: "Absolution and final blessing", latin: "Absolutio et Benedictio Finalis")
        case .afterConfession:
            return BilingualSectionTitle(english: "After confession", latin: "Post Confessionem")
        }
    }
}

enum SimpleSin: String, CaseIterable, Identifiable, Hashable, Sendable {
    case skippedMass
    case didNotPray
    case usedGodsNameBadly
    case disobeyedAuthority
    case hurtSomeoneOrStayedAngry
    case liedOrGossiped
    case stoleOrCheated
    case purity
    case drunkOrDrugs
    case selfishOrJealous

    var id: Self { self }

    var text: String {
        switch self {
        case .skippedMass:
            return "I skipped Sunday Mass."
        case .didNotPray:
            return "I did not pray."
        case .usedGodsNameBadly:
            return "I used God's name badly."
        case .disobeyedAuthority:
            return "I disobeyed or disrespected someone in charge."
        case .hurtSomeoneOrStayedAngry:
            return "I hurt someone or stayed angry."
        case .liedOrGossiped:
            return "I lied or gossiped."
        case .stoleOrCheated:
            return "I stole or cheated."
        case .purity:
            return "I sinned against purity (thoughts, looking or actions)."
        case .drunkOrDrugs:
            return "I got drunk or used drugs."
        case .selfishOrJealous:
            return "I was selfish or jealous."
        }
    }
}

enum SimpleLastConfession: String, CaseIterable, Identifiable, Hashable, Sendable {
    case thisWeek
    case thisMonth
    case thisYear
    case longer
    case firstTime
    case dontKnow

    var id: Self { self }

    var title: String {
        switch self {
        case .thisWeek:
            return "This week"
        case .thisMonth:
            return "This month"
        case .thisYear:
            return "This year"
        case .longer:
            return "Longer"
        case .firstTime:
            return "First time"
        case .dontKnow:
            return "I don't know"
        }
    }

    var sentence: String {
        switch self {
        case .thisWeek:
            return "It has been about a week since my last confession."
        case .thisMonth:
            return "It has been about a month since my last confession."
        case .thisYear:
            return "It has been about a year since my last confession."
        case .longer:
            return "It has been longer than a year since my last confession."
        case .firstTime:
            return "This is my first confession."
        case .dontKnow:
            return "I don't remember when my last confession was."
        }
    }
}

enum SimpleStage: Hashable, Sendable {
    case sins
    case lastConfession
    case guide
}

enum SimpleGuideStep: Int, CaseIterable, Identifiable, Hashable, Sendable {
    case signOfTheCross
    case confessionOpening
    case confessionSins
    case penance
    case contrition
    case absolution
    case afterConfession

    var id: Int { rawValue }
    var number: Int { rawValue + 1 }

    var title: BilingualSectionTitle {
        switch self {
        case .signOfTheCross:
            return BilingualSectionTitle(english: "Sign of the Cross", latin: "Signum Crucis")
        case .confessionOpening:
            return BilingualSectionTitle(english: "Confession", latin: "Confessio")
        case .confessionSins:
            return BilingualSectionTitle(english: "My sins", latin: "Peccata Mea")
        case .penance:
            return BilingualSectionTitle(english: "Penance", latin: "Paenitentia")
        case .contrition:
            return BilingualSectionTitle(english: "Prayer of Contrition", latin: "Actus Contritionis")
        case .absolution:
            return BilingualSectionTitle(english: "Absolution and final blessing", latin: "Absolutio et Benedictio Finalis")
        case .afterConfession:
            return BilingualSectionTitle(english: "After confession", latin: "Post Confessionem")
        }
    }
}

enum GuideHeadings {
    static let guide = BilingualSectionTitle(english: "Confession Guide", latin: "Ordo Confessionis")
    static let penancePrayers = BilingualSectionTitle(
        english: "Penance prayers",
        latin: "Pater Noster, Ave Maria, Gloria Patri"
    )
    static let ourFather = BilingualSectionTitle(english: "Our Father", latin: "Pater Noster")
    static let hailMary = BilingualSectionTitle(english: "Hail Mary", latin: "Ave Maria")
    static let gloryBe = BilingualSectionTitle(english: "Glory Be", latin: "Gloria Patri")
    static let examination = BilingualSectionTitle(english: "Examination of Conscience", latin: "Examen Conscientiae")
    static let lastConfession = BilingualSectionTitle(english: "Last Confession", latin: "Ultima Confessio")
    static let chooseSins = BilingualSectionTitle(english: "Choose your sins", latin: "Examen Conscientiae")
}
