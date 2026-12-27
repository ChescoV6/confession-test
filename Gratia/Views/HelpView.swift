import SwiftUI

struct HelpView: View {
    var body: some View {
        ZStack {
            GratiaBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("New or been a while?")
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                            .foregroundStyle(GratiaTheme.ivory)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)

                        GratiaOrnament()

                        RubricText(
                            text: "A plain guide to confession, for anyone who feels unsure.",
                            size: 16
                        )
                    }

                    HelpCard(title: "What confession is") {
                        HelpParagraph(text: "Confession is the sacrament in which we tell our sins to a priest and receive God's forgiveness. It is also called the Sacrament of Penance or Reconciliation.")
                        HelpParagraph(text: "The priest acts in the person of Christ. He is bound by the seal of confession and may never reveal what you tell him.")
                    }

                    HelpCard(title: "How to prepare") {
                        HelpParagraph(text: "Set aside a quiet moment. Ask the Holy Spirit to help you see your sins clearly.")
                        HelpParagraph(text: "Look honestly at your life. Be sorry for what is wrong, and resolve to do better with God's grace.")
                        HelpParagraph(text: "You can use Gratia to examine your conscience and prepare what to say. You do not need to bring anything except yourself.")
                    }

                    HelpCard(title: "What happens") {
                        HelpNumberedLine(number: 1, text: "The priest welcomes you. You may begin with the Sign of the Cross.")
                        HelpNumberedLine(number: 2, text: "He may read a short passage of Scripture.")
                        HelpNumberedLine(number: 3, text: "You tell him your sins. He may ask a question or offer advice.")
                        HelpNumberedLine(number: 4, text: "He gives you a penance.")
                        HelpNumberedLine(number: 5, text: "You pray an Act of Contrition, or pray in your own words.")
                        HelpNumberedLine(number: 6, text: "He gives you absolution.")
                        HelpNumberedLine(number: 7, text: "You thank God, return to the pew, and do your penance.")
                    }

                    HelpCard(title: "If you are nervous or stuck") {
                        HelpParagraph(text: "Tell the priest how you feel: “Father, I am nervous. Please help me.”")
                        HelpParagraph(text: "You may read from Gratia or from a note. You do not have to remember every word.")
                        HelpParagraph(text: "If you forget something, do not be afraid. You can mention it next time. If you do not know the Act of Contrition, tell the priest, and he will help you pray it.")
                        HelpParagraph(text: "You can always begin simply: “Bless me, Father, for I have sinned.”")
                    }

                    HelpCard(title: "Common questions") {
                        HelpQuestion(
                            question: "It has been many years. Can I still go?",
                            answer: "Yes. The priest will be glad you came. Tell him it has been a long time and ask him to help you."
                        )
                        HelpDivider()
                        HelpQuestion(
                            question: "What if I cannot remember every sin?",
                            answer: "Do your best. Confess the sins you remember after examining your conscience. If you forget one without meaning to, you may confess it next time."
                        )
                        HelpDivider()
                        HelpQuestion(
                            question: "Will the priest tell anyone?",
                            answer: "No. The seal of confession is absolute. A priest may never reveal what he hears in confession."
                        )
                        HelpDivider()
                        HelpQuestion(
                            question: "What if I am not sure something was a sin?",
                            answer: "Tell the priest what happened and that you are unsure. He will help you understand and decide what to do."
                        )
                        HelpDivider()
                        HelpQuestion(
                            question: "Do I have to be perfect before I go?",
                            answer: "No. Confession is for sinners. Come as you are, with honest sorrow and a desire to turn back to God."
                        )
                        HelpDivider()
                        HelpQuestion(
                            question: "What if I am still learning how to go?",
                            answer: "Use the guide in Gratia. You may read every word from your phone, or ask the priest to help you. He will guide you."
                        )
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollEdgeEffectStyle(.soft, for: .bottom)
        }
        .gratiaScreenChrome()
    }
}

private struct HelpCard<Content: View>: View {
    let title: String
    private let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(GratiaTheme.accent)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(GratiaTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(GratiaTheme.ivory.opacity(0.07), lineWidth: 1)
        )
    }
}

private struct HelpParagraph: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.body)
            .foregroundStyle(GratiaTheme.ivory.opacity(0.92))
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct HelpNumberedLine: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)")
                .font(.system(.subheadline, design: .serif, weight: .bold))
                .foregroundStyle(GratiaTheme.background)
                .frame(width: 24, height: 24)
                .background(Circle().fill(GratiaTheme.accent))
                .accessibilityHidden(true)

            Text(text)
                .font(.body)
                .foregroundStyle(GratiaTheme.ivory.opacity(0.92))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct HelpQuestion: View {
    let question: String
    let answer: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(question)
                .font(.body.weight(.semibold))
                .foregroundStyle(GratiaTheme.ivory)
                .fixedSize(horizontal: false, vertical: true)

            Text(answer)
                .font(.body)
                .foregroundStyle(GratiaTheme.ivory.opacity(0.86))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct HelpDivider: View {
    var body: some View {
        Rectangle()
            .fill(GratiaTheme.ivory.opacity(0.08))
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}
