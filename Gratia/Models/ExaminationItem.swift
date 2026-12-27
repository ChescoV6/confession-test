import Foundation

struct ExaminationItem: Identifiable, Hashable, Sendable {
    enum Section: String, CaseIterable, Identifiable, Hashable, Sendable {
        case responsibilitiesToGod = "Responsibilities to God"
        case responsibilitiesToOthersAndMyself = "Responsibilities to Others and Myself"

        var id: Self { self }

        var title: String { rawValue }
    }

    let id: Int
    let section: Section
    let question: String
    let statement: String
}

extension ExaminationItem {
    static let all: [ExaminationItem] = [
        ExaminationItem(
            id: 1,
            section: .responsibilitiesToGod,
            question: "Have I missed Mass on Sunday, or been rebellious and stubborn about going?",
            statement: "I have missed Mass on Sunday, or been rebellious and stubborn about going."
        ),
        ExaminationItem(
            id: 2,
            section: .responsibilitiesToGod,
            question: "Have I daydreamed instead of participating in the Mass?",
            statement: "I have daydreamed instead of participating in the Mass."
        ),
        ExaminationItem(
            id: 3,
            section: .responsibilitiesToGod,
            question: "Have I neglected to pray every day?",
            statement: "I have not prayed every day."
        ),
        ExaminationItem(
            id: 4,
            section: .responsibilitiesToGod,
            question: "Have I neglected to read the Bible?",
            statement: "I have not read the Bible."
        ),
        ExaminationItem(
            id: 5,
            section: .responsibilitiesToGod,
            question: "Have I been rebellious toward God and his commands?",
            statement: "I have been rebellious toward God and his commands."
        ),
        ExaminationItem(
            id: 6,
            section: .responsibilitiesToGod,
            question: "Have I misused the name of God by swearing or cursing?",
            statement: "I have misused the name of God by swearing or cursing."
        ),
        ExaminationItem(
            id: 7,
            section: .responsibilitiesToGod,
            question: "Have I neglected to tell the Father that I love him for creating me and making me his son or daughter?",
            statement: "I have not told the Father that I love him for creating me and making me his child."
        ),
        ExaminationItem(
            id: 8,
            section: .responsibilitiesToGod,
            question: "Have I neglected to thank Jesus for becoming man, dying for my sins and rising to give me eternal life?",
            statement: "I have not thanked Jesus for becoming man, dying for my sins and rising to give me eternal life."
        ),
        ExaminationItem(
            id: 9,
            section: .responsibilitiesToGod,
            question: "Have I neglected to ask the Holy Spirit to help me conquer sin and temptation and obey God's commands?",
            statement: "I have not asked the Holy Spirit to help me conquer sin and temptation and obey God's commands."
        ),
        ExaminationItem(
            id: 10,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I been rebellious, disobedient or disrespectful to my parents, teachers or others in authority?",
            statement: "I have been rebellious, disobedient or disrespectful to those in authority over me."
        ),
        ExaminationItem(
            id: 11,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I lied to or deceived my parents or others?",
            statement: "I have lied to or deceived my parents or others."
        ),
        ExaminationItem(
            id: 12,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I been arrogant or stubborn?",
            statement: "I have been arrogant or stubborn."
        ),
        ExaminationItem(
            id: 13,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I talked back to my parents or those in authority?",
            statement: "I have talked back to my parents or those in authority."
        ),
        ExaminationItem(
            id: 14,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I given in to anger, or nursed grudges and resentments?",
            statement: "I have given in to anger, or nursed grudges and resentments."
        ),
        ExaminationItem(
            id: 15,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I refused to forgive others?",
            statement: "I have refused to forgive others."
        ),
        ExaminationItem(
            id: 16,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I cultivated hatred?",
            statement: "I have cultivated hatred."
        ),
        ExaminationItem(
            id: 17,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I looked at others lustfully?",
            statement: "I have looked at others lustfully."
        ),
        ExaminationItem(
            id: 18,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I engaged in sexual fantasies?",
            statement: "I have engaged in sexual fantasies."
        ),
        ExaminationItem(
            id: 19,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I read or watched pornography?",
            statement: "I have read or watched pornography."
        ),
        ExaminationItem(
            id: 20,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I masturbated?",
            statement: "I have masturbated."
        ),
        ExaminationItem(
            id: 21,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I lustfully kissed or sexually touched someone?",
            statement: "I have lustfully kissed or sexually touched someone."
        ),
        ExaminationItem(
            id: 22,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I had sexual intercourse outside of marriage?",
            statement: "I have had sexual intercourse outside of marriage."
        ),
        ExaminationItem(
            id: 23,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I had an abortion or encouraged another to have one?",
            statement: "I have had an abortion or encouraged another to have one."
        ),
        ExaminationItem(
            id: 24,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I gossiped about others?",
            statement: "I have gossiped about others."
        ),
        ExaminationItem(
            id: 25,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I slandered anyone?",
            statement: "I have slandered others."
        ),
        ExaminationItem(
            id: 26,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I told lies about others?",
            statement: "I have told lies about others."
        ),
        ExaminationItem(
            id: 27,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I mocked or made fun of others?",
            statement: "I have mocked or made fun of others."
        ),
        ExaminationItem(
            id: 28,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I lied or cheated?",
            statement: "I have lied or cheated."
        ),
        ExaminationItem(
            id: 29,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I stolen anything?",
            statement: "I have stolen."
        ),
        ExaminationItem(
            id: 30,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I failed to return or pay back what I stole?",
            statement: "I have not returned or paid back what I stole."
        ),
        ExaminationItem(
            id: 31,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I been selfish or spiteful toward others?",
            statement: "I have been selfish or spiteful toward others."
        ),
        ExaminationItem(
            id: 32,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I been jealous?",
            statement: "I have been jealous."
        ),
        ExaminationItem(
            id: 33,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I gotten drunk or taken drugs?",
            statement: "I have gotten drunk or taken drugs."
        ),
        ExaminationItem(
            id: 34,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I taken part in the occult: ouija boards, fortune tellers, séances, channeling or astrology?",
            statement: "I have taken part in the occult."
        ),
        ExaminationItem(
            id: 35,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I failed to be patient, kind, gentle and self-controlled?",
            statement: "I have not been patient, kind, gentle and self-controlled."
        ),
        ExaminationItem(
            id: 36,
            section: .responsibilitiesToOthersAndMyself,
            question: "Have I failed to do something good when my conscience told me to?",
            statement: "I have failed to do something good when my conscience told me to."
        )
    ]

    static func items(in section: Section) -> [ExaminationItem] {
        all.filter { $0.section == section }
    }
}

struct ExaminationGroup: Identifiable, Hashable, Sendable {
    let id: Int
    let title: BilingualSectionTitle
    let itemIDs: [Int]

    var items: [ExaminationItem] {
        itemIDs.compactMap { id in
            ExaminationItem.all.first { $0.id == id }
        }
    }
}

extension ExaminationGroup {
    static let all: [ExaminationGroup] = [
        ExaminationGroup(
            id: 1,
            title: BilingualSectionTitle(english: "The First Commandment", latin: "Primum Mandatum"),
            itemIDs: [3, 4, 5, 7, 8, 9, 34]
        ),
        ExaminationGroup(
            id: 2,
            title: BilingualSectionTitle(english: "The Second Commandment", latin: "Secundum Mandatum"),
            itemIDs: [6]
        ),
        ExaminationGroup(
            id: 3,
            title: BilingualSectionTitle(english: "The Third Commandment", latin: "Tertium Mandatum"),
            itemIDs: [1, 2]
        ),
        ExaminationGroup(
            id: 4,
            title: BilingualSectionTitle(english: "The Fourth Commandment", latin: "Quartum Mandatum"),
            itemIDs: [10, 13]
        ),
        ExaminationGroup(
            id: 5,
            title: BilingualSectionTitle(english: "The Fifth Commandment", latin: "Quintum Mandatum"),
            itemIDs: [14, 15, 16, 23, 33]
        ),
        ExaminationGroup(
            id: 6,
            title: BilingualSectionTitle(english: "The Sixth and Ninth Commandments", latin: "Sextum et Nonum Mandatum"),
            itemIDs: [17, 18, 19, 20, 21, 22]
        ),
        ExaminationGroup(
            id: 7,
            title: BilingualSectionTitle(english: "The Seventh and Tenth Commandments", latin: "Septimum et Decimum Mandatum"),
            itemIDs: [29, 30, 32]
        ),
        ExaminationGroup(
            id: 8,
            title: BilingualSectionTitle(english: "The Eighth Commandment", latin: "Octavum Mandatum"),
            itemIDs: [11, 24, 25, 26, 27, 28]
        ),
        ExaminationGroup(
            id: 9,
            title: BilingualSectionTitle(english: "Virtues and omissions", latin: "Virtutes et Omissiones"),
            itemIDs: [12, 31, 35, 36]
        )
    ]
}
