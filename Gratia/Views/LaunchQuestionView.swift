import Foundation
import SwiftUI

struct LaunchQuestionView: View {
    let onFinished: () -> Void
    @State private var answer: LaunchAnswer?

    var body: some View {
        ZStack {
            GratiaTheme.background
                .ignoresSafeArea()

            if let answer {
                LaunchAnswerScene(answer: answer, onFinished: onFinished)
                    .id(answer)
                    .transition(.opacity)
            } else {
                questionPanel
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
        .fontDesign(.serif)
    }

    private var questionPanel: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    Spacer(minLength: 22)

                    Text("Have you been to confession?")
                        .font(.system(.largeTitle, design: .serif, weight: .bold))
                        .foregroundStyle(GratiaTheme.ivory)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    Text("Your answer is private and is never saved.")
                        .font(.system(.subheadline, design: .serif))
                        .foregroundStyle(GratiaTheme.secondaryText)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 12)

                    VStack(spacing: 12) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                answer = .yes
                            }
                        } label: {
                            Text("Yes")
                                .font(.system(.title3, design: .serif, weight: .semibold))
                                .lineLimit(nil)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(GratiaTheme.accentDeep)
                        .controlSize(.large)
                        .buttonBorderShape(.capsule)

                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                answer = .no
                            }
                        } label: {
                            Text("No")
                                .font(.system(.title3, design: .serif, weight: .semibold))
                                .lineLimit(nil)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .tint(GratiaTheme.ivory)
                        .controlSize(.large)
                        .buttonBorderShape(.capsule)
                    }
                    .frame(maxWidth: 320)

                    Spacer(minLength: 22)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

private enum LaunchAnswer: Hashable {
    case yes
    case no

    var speechText: String {
        switch self {
        case .yes:
            return "Phew!"
        case .no:
            return "Why didn't I go to confession?!"
        }
    }

    var staticProgress: Double {
        switch self {
        case .yes:
            return 0.68
        case .no:
            return 0.45
        }
    }

    var backgroundColors: [Color] {
        switch self {
        case .yes:
            return [Color(hex: 0x1A1118), Color(hex: 0x2A171C), Color(hex: 0x0E0D12)]
        case .no:
            return [Color(hex: 0x1A0A0A), Color(hex: 0x35110E), Color(hex: 0x0E0D12)]
        }
    }
}

private struct LaunchAnswerScene: View {
    let answer: LaunchAnswer
    let onFinished: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt = Date()
    @State private var didFinish = false
    private let duration: TimeInterval = 4.0

    var body: some View {
        ZStack(alignment: .topTrailing) {
            GeometryReader { proxy in
                Group {
                    if reduceMotion {
                        ZStack {
                            LaunchSceneView(answer: answer, progress: answer.staticProgress)
                            speechBubble(in: proxy.size, elapsed: answer.staticProgress * duration)
                        }
                    } else {
                        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                            let progress = progress(at: timeline.date)
                            ZStack {
                                LaunchSceneView(answer: answer, progress: progress)
                                speechBubble(in: proxy.size, elapsed: progress * duration)
                            }
                        }
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .ignoresSafeArea()

            Button {
                finish()
            } label: {
                Text("Skip")
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .lineLimit(nil)
            }
            .buttonStyle(.glass)
            .tint(GratiaTheme.ivory)
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .accessibilityHint(Text("Closes the animation and opens the home screen"))
        }
        .background(GratiaTheme.background.ignoresSafeArea())
        .task {
            await play()
        }
    }

    private func progress(at date: Date) -> Double {
        let elapsed = max(0, date.timeIntervalSince(startedAt))
        return min(elapsed / duration, 1)
    }

    private func play() async {
        startedAt = Date()
        didFinish = false
        try? await Task.sleep(for: .seconds(duration))
        guard !Task.isCancelled else {
            return
        }
        finish()
    }

    private func finish() {
        guard !didFinish else {
            return
        }
        didFinish = true
        onFinished()
    }

    @ViewBuilder
    private func speechBubble(in size: CGSize, elapsed: TimeInterval) -> some View {
        let showTime: TimeInterval = answer == .yes ? 1.15 : 0.35
        if elapsed >= showTime {
            let appear = min(1, (elapsed - showTime) / 0.2)
            let scale = min(size.width / 390, size.height / 780)
            let originX = (size.width - 390 * scale) / 2
            let originY = (size.height - 780 * scale) / 2
            SpeechBubble(text: answer.speechText)
                .frame(maxWidth: min(size.width - 48, 310))
                .scaleEffect(reduceMotion ? 1 : CGFloat(0.85 + 0.15 * appear), anchor: .bottom)
                .opacity(appear)
                .position(x: originX + 195 * scale, y: originY + 160 * scale)
        }
    }
}

private struct SpeechBubble: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(.title3, design: .serif, weight: .bold))
            .foregroundStyle(Color(hex: 0x2A1714))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .background(
                SpeechBubbleShape()
                    .fill(Color(hex: 0xFFF6E8))
                    .shadow(color: .black.opacity(0.28), radius: 10, y: 5)
            )
    }
}

private struct SpeechBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: max(0, rect.height - 12))
        var path = Path(roundedRect: body, cornerRadius: 18, style: .continuous)
        var tail = Path()
        tail.move(to: CGPoint(x: rect.midX - 10, y: body.maxY - 1))
        tail.addLine(to: CGPoint(x: rect.midX + 2, y: rect.maxY))
        tail.addLine(to: CGPoint(x: rect.midX + 12, y: body.maxY - 1))
        tail.closeSubpath()
        path.addPath(tail)
        return path
    }
}

private struct LaunchSceneView: View {
    let answer: LaunchAnswer
    let progress: Double

    var body: some View {
        Canvas { context, size in
            let painter = LaunchScenePainter(answer: answer, progress: progress)
            painter.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct FlameSpec {
    let x: CGFloat
    let baseY: CGFloat
    let width: CGFloat
    let height: CGFloat
    let phase: Double
}

private enum LaunchPalette {
    static let ink = Color(hex: 0x2B1712)
    static let skin = Color(hex: 0xF2C7A0)
    static let cheek = Color(hex: 0xE78E7C)
    static let hair = Color(hex: 0x4A2A1B)
    static let robe = Color(hex: 0xF4EFE3)
    static let robeShade = Color(hex: 0xD9CDBD)
    static let sash = Color(hex: 0xD4B26A)
    static let sweat = Color(hex: 0x9FD8F0)
}

private struct LaunchScenePainter {
    let answer: LaunchAnswer
    let progress: Double

    private var elapsed: Double {
        progress * 4.0
    }

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let width = size.width
        let height = size.height
        let background = Gradient(colors: answer.backgroundColors)
        context.fill(
            Path { $0.addRect(CGRect(origin: .zero, size: size)) },
            with: .linearGradient(
                background,
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: height)
            )
        )

        let scale = min(width / 390, height / 780)
        let originX = (width - 390 * scale) / 2
        let originY = (height - 780 * scale) / 2
        context.transform = CGAffineTransform(translationX: originX, y: originY)
            .scaledBy(x: scale, y: scale)

        drawScene(in: &context)
    }

    private func drawScene(in context: inout GraphicsContext) {
        let isYes = answer == .yes
        let flameIntensity: Double = isYes ? 1 - smoothstep(0.45, 1.2, elapsed) : 1
        let wipe: Double = isYes
            ? smoothstep(1.05, 1.35, elapsed) * (1 - smoothstep(1.95, 2.25, elapsed))
            : 0
        let rays: Double = isYes ? smoothstep(2.1, 2.8, elapsed) : 0
        let relieved = isYes && elapsed >= 1.15

        if isYes, rays > 0.01 {
            context.fill(
                Path(ellipseIn: CGRect(x: 15, y: 75, width: 360, height: 530)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFE6A8).opacity(0.55 * rays),
                        Color(hex: 0xFFD27A).opacity(0.16 * rays),
                        Color.clear
                    ]),
                    center: CGPoint(x: 195, y: 340),
                    startRadius: 10,
                    endRadius: 220
                )
            )
            drawRays(in: &context, alpha: rays)
        }

        if !isYes || flameIntensity > 0.01 {
            context.fill(
                Path(ellipseIn: CGRect(x: 20, y: 425, width: 350, height: 255)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(hex: 0xFF5A1F).opacity(0.32 * flameIntensity),
                        Color.clear
                    ]),
                    center: CGPoint(x: 195, y: 585),
                    startRadius: 10,
                    endRadius: 190
                )
            )
        }

        context.fill(
            Path(ellipseIn: CGRect(x: 82, y: 606, width: 226, height: 34)),
            with: .color(Color.black.opacity(0.28))
        )

        drawFlames(in: &context, intensity: flameIntensity, front: false)
        drawPerson(in: &context, wipe: wipe, relieved: relieved)
        drawFlames(in: &context, intensity: flameIntensity, front: true)
    }

    private func drawRays(in context: inout GraphicsContext, alpha: Double) {
        let origin = CGPoint(x: 195, y: -30)
        let angles: [Double] = [-0.48, -0.32, -0.16, 0.0, 0.16, 0.32, 0.48]
        let reach: CGFloat = 760

        for (index, angle) in angles.enumerated() {
            let halfWidth = 0.035 + Double(index % 3) * 0.012
            let leftAngle = angle - halfWidth
            let rightAngle = angle + halfWidth
            let p1 = CGPoint(
                x: origin.x + reach * CGFloat(sin(leftAngle)),
                y: origin.y + reach * CGFloat(cos(leftAngle))
            )
            let p2 = CGPoint(
                x: origin.x + reach * CGFloat(sin(rightAngle)),
                y: origin.y + reach * CGFloat(cos(rightAngle))
            )

            var ray = Path()
            ray.move(to: origin)
            ray.addLine(to: p1)
            ray.addLine(to: p2)
            ray.closeSubpath()

            let shimmer = 0.75 + 0.25 * sin(elapsed * 2.2 + Double(index))
            context.fill(
                ray,
                with: .color(Color(hex: 0xFFE3A3).opacity(0.24 * alpha * shimmer))
            )
        }
    }

    private func drawFlames(in context: inout GraphicsContext, intensity: Double, front: Bool) {
        guard intensity > 0.01 else {
            return
        }

        let specs: [FlameSpec] = front
            ? [
                FlameSpec(x: 120, baseY: 632, width: 62, height: 96, phase: 0.4),
                FlameSpec(x: 160, baseY: 648, width: 54, height: 82, phase: 1.6),
                FlameSpec(x: 195, baseY: 654, width: 58, height: 88, phase: 2.7),
                FlameSpec(x: 232, baseY: 646, width: 54, height: 80, phase: 3.4),
                FlameSpec(x: 270, baseY: 632, width: 60, height: 94, phase: 4.6)
            ]
            : [
                FlameSpec(x: 92, baseY: 620, width: 92, height: 205, phase: 0.2),
                FlameSpec(x: 132, baseY: 632, width: 82, height: 170, phase: 1.1),
                FlameSpec(x: 258, baseY: 632, width: 84, height: 180, phase: 2.2),
                FlameSpec(x: 298, baseY: 620, width: 92, height: 200, phase: 3.0),
                FlameSpec(x: 195, baseY: 640, width: 96, height: 125, phase: 4.1)
            ]

        for spec in specs {
            let flicker = 0.86 + 0.14 * sin(elapsed * 7.5 + spec.phase)
            let height = spec.height * CGFloat(intensity * flicker)
            let width = spec.width * CGFloat(0.86 + 0.14 * intensity)
            let sway = CGFloat(sin(elapsed * 5.2 + spec.phase)) * width * 0.16

            let outer = flamePath(cx: spec.x, baseY: spec.baseY, width: width, height: height, sway: sway)
            context.fill(outer, with: .color(Color(hex: 0xE2481F).opacity(0.92)))

            let middle = flamePath(cx: spec.x, baseY: spec.baseY, width: width * 0.72, height: height * 0.78, sway: sway * 0.85)
            context.fill(middle, with: .color(Color(hex: 0xF58A2A).opacity(0.95)))

            let inner = flamePath(cx: spec.x, baseY: spec.baseY, width: width * 0.44, height: height * 0.55, sway: sway * 0.7)
            context.fill(inner, with: .color(Color(hex: 0xFFD166).opacity(0.95)))
        }
    }

    private func flamePath(cx: CGFloat, baseY: CGFloat, width: CGFloat, height: CGFloat, sway: CGFloat) -> Path {
        let half = width / 2
        let tipX = cx + sway
        var path = Path()
        path.move(to: CGPoint(x: tipX, y: baseY - height))
        path.addCurve(
            to: CGPoint(x: cx + half, y: baseY - height * 0.30),
            control1: CGPoint(x: cx + half * 0.35 + sway, y: baseY - height * 0.74),
            control2: CGPoint(x: cx + half, y: baseY - height * 0.56)
        )
        path.addQuadCurve(
            to: CGPoint(x: cx, y: baseY),
            control: CGPoint(x: cx + half * 0.88, y: baseY - height * 0.04)
        )
        path.addQuadCurve(
            to: CGPoint(x: cx - half, y: baseY - height * 0.30),
            control: CGPoint(x: cx - half * 0.88, y: baseY - height * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: tipX, y: baseY - height),
            control1: CGPoint(x: cx - half, y: baseY - height * 0.56),
            control2: CGPoint(x: cx - half * 0.35 + sway, y: baseY - height * 0.74)
        )
        path.closeSubpath()
        return path
    }

    private func drawPerson(in context: inout GraphicsContext, wipe: Double, relieved: Bool) {
        let outline = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)

        let neck = Path(roundedRect: CGRect(x: 186, y: 366, width: 18, height: 34), cornerRadius: 8)
        context.fill(neck, with: .color(LaunchPalette.skin))
        context.stroke(neck, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5))

        context.fill(Path(ellipseIn: CGRect(x: 150, y: 592, width: 42, height: 22)), with: .color(LaunchPalette.ink))
        context.fill(Path(ellipseIn: CGRect(x: 198, y: 592, width: 42, height: 22)), with: .color(LaunchPalette.ink))

        var robe = Path()
        robe.move(to: CGPoint(x: 162, y: 394))
        robe.addQuadCurve(to: CGPoint(x: 195, y: 384), control: CGPoint(x: 176, y: 380))
        robe.addQuadCurve(to: CGPoint(x: 228, y: 394), control: CGPoint(x: 214, y: 380))
        robe.addCurve(
            to: CGPoint(x: 246, y: 604),
            control1: CGPoint(x: 240, y: 470),
            control2: CGPoint(x: 250, y: 550)
        )
        robe.addQuadCurve(to: CGPoint(x: 144, y: 604), control: CGPoint(x: 195, y: 620))
        robe.addCurve(
            to: CGPoint(x: 162, y: 394),
            control1: CGPoint(x: 140, y: 550),
            control2: CGPoint(x: 150, y: 470)
        )
        robe.closeSubpath()
        context.fill(robe, with: .color(LaunchPalette.robe))
        context.stroke(robe, with: .color(LaunchPalette.ink), style: outline)

        var fold = Path()
        fold.move(to: CGPoint(x: 214, y: 420))
        fold.addQuadCurve(to: CGPoint(x: 224, y: 584), control: CGPoint(x: 229, y: 500))
        context.stroke(fold, with: .color(LaunchPalette.robeShade), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        let sash = Path(roundedRect: CGRect(x: 150, y: 496, width: 90, height: 12), cornerRadius: 6)
        context.fill(sash, with: .color(LaunchPalette.sash))
        context.stroke(sash, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5))

        drawLimb(
            in: &context,
            from: CGPoint(x: 160, y: 408),
            control: CGPoint(x: 148, y: 455),
            to: CGPoint(x: 138, y: 500),
            handRadius: 10.5
        )

        context.fill(Path(ellipseIn: CGRect(x: 144, y: 330, width: 18, height: 22)), with: .color(LaunchPalette.skin))
        context.stroke(Path(ellipseIn: CGRect(x: 144, y: 330, width: 18, height: 22)), with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5))
        context.fill(Path(ellipseIn: CGRect(x: 228, y: 330, width: 18, height: 22)), with: .color(LaunchPalette.skin))
        context.stroke(Path(ellipseIn: CGRect(x: 228, y: 330, width: 18, height: 22)), with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5))

        let head = Path(ellipseIn: CGRect(x: 152, y: 294, width: 86, height: 90))
        context.fill(head, with: .color(LaunchPalette.skin))
        context.stroke(head, with: .color(LaunchPalette.ink), style: outline)

        var hair = Path()
        hair.move(to: CGPoint(x: 152, y: 336))
        hair.addCurve(
            to: CGPoint(x: 195, y: 288),
            control1: CGPoint(x: 150, y: 302),
            control2: CGPoint(x: 170, y: 288)
        )
        hair.addCurve(
            to: CGPoint(x: 238, y: 336),
            control1: CGPoint(x: 220, y: 288),
            control2: CGPoint(x: 240, y: 302)
        )
        hair.addQuadCurve(to: CGPoint(x: 224, y: 318), control: CGPoint(x: 231, y: 326))
        hair.addQuadCurve(to: CGPoint(x: 195, y: 314), control: CGPoint(x: 212, y: 310))
        hair.addQuadCurve(to: CGPoint(x: 166, y: 318), control: CGPoint(x: 178, y: 310))
        hair.addQuadCurve(to: CGPoint(x: 152, y: 336), control: CGPoint(x: 157, y: 326))
        hair.closeSubpath()
        context.fill(hair, with: .color(LaunchPalette.hair))
        context.stroke(hair, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

        var curl = Path()
        curl.move(to: CGPoint(x: 196, y: 293))
        curl.addQuadCurve(to: CGPoint(x: 205, y: 281), control: CGPoint(x: 196, y: 278))
        context.stroke(curl, with: .color(LaunchPalette.hair), style: StrokeStyle(lineWidth: 5, lineCap: .round))

        context.fill(
            Path(ellipseIn: CGRect(x: 163, y: 354, width: 16, height: 10)),
            with: .color(LaunchPalette.cheek.opacity(0.5))
        )
        context.fill(
            Path(ellipseIn: CGRect(x: 211, y: 354, width: 16, height: 10)),
            with: .color(LaunchPalette.cheek.opacity(0.5))
        )

        if relieved {
            for eyeX in [CGFloat(178), CGFloat(212)] {
                var eye = Path()
                eye.move(to: CGPoint(x: eyeX - 7, y: 342))
                eye.addQuadCurve(to: CGPoint(x: eyeX + 7, y: 342), control: CGPoint(x: eyeX, y: 334))
                context.stroke(eye, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }

            var mouth = Path()
            mouth.move(to: CGPoint(x: 183, y: 360))
            mouth.addQuadCurve(to: CGPoint(x: 207, y: 360), control: CGPoint(x: 195, y: 372))
            context.stroke(mouth, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        } else {
            for eyeX in [CGFloat(178), CGFloat(212)] {
                let eye = Path(ellipseIn: CGRect(x: eyeX - 7, y: 334, width: 14, height: 17))
                context.fill(eye, with: .color(.white))
                context.stroke(eye, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5))
                context.fill(
                    Path(ellipseIn: CGRect(x: eyeX - 2.5, y: 339, width: 5.5, height: 6.5)),
                    with: .color(LaunchPalette.ink)
                )
            }

            var leftBrow = Path()
            leftBrow.move(to: CGPoint(x: 168, y: 328))
            leftBrow.addLine(to: CGPoint(x: 184, y: 323))
            context.stroke(leftBrow, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

            var rightBrow = Path()
            rightBrow.move(to: CGPoint(x: 206, y: 323))
            rightBrow.addLine(to: CGPoint(x: 222, y: 328))
            context.stroke(rightBrow, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

            if answer == .no {
                context.fill(
                    Path(ellipseIn: CGRect(x: 185, y: 355, width: 20, height: 24)),
                    with: .color(LaunchPalette.ink)
                )
                context.fill(
                    Path(ellipseIn: CGRect(x: 190, y: 368, width: 10, height: 7)),
                    with: .color(LaunchPalette.cheek)
                )
            } else {
                context.fill(
                    Path(ellipseIn: CGRect(x: 187, y: 356, width: 16, height: 13)),
                    with: .color(LaunchPalette.ink)
                )
            }
        }

        if answer == .yes {
            let sweat = 1 - smoothstep(0.85, 1.25, elapsed)
            if sweat > 0.02 {
                let dropX: CGFloat = 226
                let dropY: CGFloat = 318
                var drop = Path()
                drop.move(to: CGPoint(x: dropX, y: dropY - 8))
                drop.addQuadCurve(to: CGPoint(x: dropX + 5, y: dropY + 2), control: CGPoint(x: dropX + 4, y: dropY - 3))
                drop.addQuadCurve(to: CGPoint(x: dropX, y: dropY + 8), control: CGPoint(x: dropX + 4, y: dropY + 8))
                drop.addQuadCurve(to: CGPoint(x: dropX - 5, y: dropY + 2), control: CGPoint(x: dropX - 4, y: dropY + 8))
                drop.addQuadCurve(to: CGPoint(x: dropX, y: dropY - 8), control: CGPoint(x: dropX - 4, y: dropY - 3))
                drop.closeSubpath()
                context.fill(drop, with: .color(LaunchPalette.sweat.opacity(0.9 * sweat)))
                context.stroke(drop, with: .color(LaunchPalette.ink.opacity(0.5 * sweat)), style: StrokeStyle(lineWidth: 1.8))
            }
        }

        let wipeAmount = CGFloat(wipe)
        let restHand = CGPoint(x: 252, y: 500)
        let wipeHand = CGPoint(
            x: 214 + CGFloat(sin(elapsed * 12)) * 2.5,
            y: 322
        )
        let hand = CGPoint(
            x: restHand.x + (wipeHand.x - restHand.x) * wipeAmount,
            y: restHand.y + (wipeHand.y - restHand.y) * wipeAmount
        )
        let control = CGPoint(x: 258 + 4 * wipeAmount, y: 455 - 105 * wipeAmount)
        drawLimb(
            in: &context,
            from: CGPoint(x: 230, y: 408),
            control: control,
            to: hand,
            handRadius: 10.5
        )
    }

    private func drawLimb(
        in context: inout GraphicsContext,
        from start: CGPoint,
        control: CGPoint,
        to end: CGPoint,
        handRadius: CGFloat
    ) {
        var path = Path()
        path.move(to: start)
        path.addQuadCurve(to: end, control: control)
        context.stroke(
            path,
            with: .color(LaunchPalette.ink),
            style: StrokeStyle(lineWidth: 23, lineCap: .round, lineJoin: .round)
        )
        context.stroke(
            path,
            with: .color(LaunchPalette.robe),
            style: StrokeStyle(lineWidth: 17, lineCap: .round, lineJoin: .round)
        )
        let hand = Path(ellipseIn: CGRect(x: end.x - handRadius, y: end.y - handRadius, width: handRadius * 2, height: handRadius * 2))
        context.fill(hand, with: .color(LaunchPalette.skin))
        context.stroke(hand, with: .color(LaunchPalette.ink), style: StrokeStyle(lineWidth: 2.5))
    }
}

private func smoothstep(_ edge0: Double, _ edge1: Double, _ value: Double) -> Double {
    let t = min(max((value - edge0) / (edge1 - edge0), 0), 1)
    return t * t * (3 - 2 * t)
}
