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
            return 0.82
        case .no:
            return 0.55
        }
    }
}

private struct LaunchAnswerScene: View {
    let answer: LaunchAnswer
    let onFinished: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt = Date()
    @State private var didFinish = false
    private let duration: TimeInterval = 6.0

    var body: some View {
        ZStack(alignment: .topTrailing) {
            GeometryReader { proxy in
                Group {
                    if reduceMotion {
                        scene(
                            size: proxy.size,
                            progress: answer.staticProgress,
                            shaderTime: Float(answer.staticProgress * duration)
                        )
                    } else {
                        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                            let progress = progress(at: timeline.date)
                            scene(
                                size: proxy.size,
                                progress: progress,
                                shaderTime: Float(progress * duration)
                            )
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

    private func scene(size: CGSize, progress: Double, shaderTime: Float) -> some View {
        let state = LaunchSceneState(answer: answer, elapsed: progress * duration)
        return ZStack {
            ZStack {
                LaunchBackdropCanvas(state: state)

                LaunchFireCanvas(state: state, layer: .back)
                    .distortionEffect(
                        ShaderLibrary.gratiaShimmer(
                            .float(shaderTime),
                            .float(state.shimmerStrength),
                            .float2(Float(size.width), Float(size.height))
                        ),
                        maxSampleOffset: CGSize(width: 12, height: 12)
                    )

                LaunchPersonCanvas(state: state)

                LaunchFireCanvas(state: state, layer: .front)
                    .distortionEffect(
                        ShaderLibrary.gratiaShimmer(
                            .float(shaderTime),
                            .float(state.shimmerStrength * 0.8),
                            .float2(Float(size.width), Float(size.height))
                        ),
                        maxSampleOffset: CGSize(width: 12, height: 12)
                    )

                LaunchParticlesCanvas(state: state)
            }
            .frame(width: size.width, height: size.height)
            .compositingGroup()
            .layerEffect(
                ShaderLibrary.gratiaBloom(
                    .float2(Float(size.width), Float(size.height)),
                    .float(state.bloomStrength),
                    .float(state.warmth)
                ),
                maxSampleOffset: CGSize(width: 6, height: 6)
            )
            .colorEffect(
                ShaderLibrary.gratiaGrade(
                    .float2(Float(size.width), Float(size.height)),
                    .float(shaderTime),
                    .float(state.warmth),
                    .float(0.46),
                    .float(0.028)
                )
            )

            LaunchWordsView(text: answer.speechText, opacity: state.wordsOpacity, isNo: answer == .no)
                .frame(width: size.width, height: size.height)

            if state.blackoutOpacity > 0.001 {
                Color.black
                    .opacity(state.blackoutOpacity)
                    .ignoresSafeArea()
            }
        }
        .frame(width: size.width, height: size.height)
    }
}

private struct LaunchWordsView: View {
    let text: String
    let opacity: Double
    let isNo: Bool

    var body: some View {
        GeometryReader { proxy in
            let fontSize = min(proxy.size.width * (isNo ? 0.075 : 0.11), isNo ? 32 : 46)
            Text(text)
                .font(.system(size: fontSize, weight: .regular, design: .serif))
                .italic()
                .foregroundStyle(GratiaTheme.ivory)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .shadow(color: Color(hex: 0xFFB866).opacity(0.38), radius: 16)
                .shadow(color: Color.black.opacity(0.55), radius: 8, y: 3)
                .frame(maxWidth: proxy.size.width * 0.82)
                .position(x: proxy.size.width * 0.5, y: proxy.size.height * (isNo ? 0.20 : 0.17))
                .opacity(opacity)
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(text))
    }
}

private struct LaunchSceneState {
    let answer: LaunchAnswer
    let elapsed: Double

    var isYes: Bool {
        answer == .yes
    }

    var fireIntensity: Double {
        if !isYes {
            return 1.0
        }
        return 1.0 - smoothstep(0.9, 2.2, elapsed)
    }

    var smokeAmount: Double {
        if !isYes {
            return 0.18 * smoothstep(0.0, 1.4, elapsed)
        }
        let rise = smoothstep(0.7, 1.8, elapsed)
        let settle = 1.0 - 0.55 * smoothstep(3.5, 5.2, elapsed)
        return rise * settle
    }

    var ashAmount: Double {
        guard isYes else {
            return 0
        }
        return smoothstep(0.9, 1.7, elapsed) * (1.0 - smoothstep(3.4, 5.0, elapsed))
    }

    var heavenAmount: Double {
        guard isYes else {
            return 0
        }
        return smoothstep(2.0, 4.5, elapsed)
    }

    var heavenBackdropOpacity: Double {
        heavenAmount
    }

    var hellBackdropOpacity: Double {
        1.0 - heavenAmount
    }

    var rayAmount: Double {
        guard isYes else {
            return 0
        }
        return smoothstep(3.1, 5.0, elapsed)
    }

    var wipeAmount: Double {
        guard isYes else {
            return 0
        }
        let raise = smoothstep(3.55, 4.15, elapsed)
        let lower = smoothstep(4.75, 5.35, elapsed)
        return raise * (1.0 - lower)
    }

    var lookUpAmount: Double {
        guard isYes else {
            return 0
        }
        return smoothstep(4.15, 5.3, elapsed)
    }

    var fireLight: Double {
        guard fireIntensity > 0.01 else {
            return 0
        }
        let flicker = 0.82 + 0.12 * sin(elapsed * 7.6) + 0.08 * sin(elapsed * 13.7 + 1.3)
        return min(max(fireIntensity * flicker, 0.0), 1.0)
    }

    var heavenLight: Double {
        guard isYes else {
            return 0
        }
        return smoothstep(2.9, 4.9, elapsed)
    }

    var wordsOpacity: Double {
        if isYes {
            return smoothstep(4.15, 4.75, elapsed)
        }
        return smoothstep(2.35, 2.95, elapsed)
    }

    var blackoutOpacity: Double {
        guard !isYes else {
            return 0
        }
        return smoothstep(5.05, 5.8, elapsed)
    }

    var burnAmount: Double {
        if isYes {
            return smoothstep(0.0, 0.7, elapsed) * (1.0 - smoothstep(2.2, 4.2, elapsed))
        }
        return smoothstep(0.2, 1.3, elapsed)
    }

    var screamAmount: Double {
        guard !isYes else {
            return 0
        }
        return smoothstep(1.95, 2.5, elapsed)
    }

    var hairLift: Double {
        if isYes {
            return 0.18 + 0.35 * heavenAmount + 0.42 * rayAmount + 0.12 * lookUpAmount
        }
        let heat = 0.22 + 0.20 * smoothstep(0.8, 2.0, elapsed)
        return min(0.9, heat + 0.34 * screamAmount + 0.06 * sin(elapsed * 2.7))
    }

    var shimmerStrength: Float {
        let base = isYes ? max(fireIntensity, smokeAmount * 0.45) : 1.0
        return Float(2.6 * base)
    }

    var bloomStrength: Float {
        if isYes {
            return Float(0.32 + 0.35 * fireIntensity + 0.28 * rayAmount)
        }
        return Float(0.58)
    }

    var warmth: Float {
        if isYes {
            return Float(0.82 * (1.0 - heavenAmount) + 0.48 * heavenAmount)
        }
        return 0.88
    }
}

private struct LaunchBackdropCanvas: View {
    let state: LaunchSceneState

    var body: some View {
        ZStack {
            if state.heavenBackdropOpacity > 0.001 {
                LaunchHeavenBackdropCanvas(state: state)
            }
            if state.hellBackdropOpacity > 0.001 {
                LaunchHellBackdropCanvas(state: state)
                    .opacity(state.hellBackdropOpacity)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct LaunchHellBackdropCanvas: View {
    let state: LaunchSceneState

    var body: some View {
        Canvas { context, size in
            let painter = LaunchHellBackdropPainter(elapsed: state.elapsed, showsFaintLight: !state.isYes)
            painter.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct LaunchHeavenBackdropCanvas: View {
    let state: LaunchSceneState

    var body: some View {
        Canvas { context, size in
            let painter = LaunchHeavenBackdropPainter(state: state)
            painter.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct LaunchHellBackdropPainter {
    let elapsed: Double
    let showsFaintLight: Bool

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let width = size.width
        let height = size.height

        context.fill(
            Path { $0.addRect(CGRect(origin: .zero, size: size)) },
            with: .linearGradient(
                Gradient(colors: [
                    Color(hex: 0x040305),
                    Color(hex: 0x0D0608),
                    Color(hex: 0x1A0B0A),
                    Color(hex: 0x070405)
                ]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: height)
            )
        )

        let pulse = 0.72 + 0.28 * sin(elapsed * 1.15 + 0.5)
        context.fill(
            Path(ellipseIn: CGRect(x: -width * 0.15, y: height * 0.50, width: width * 1.3, height: height * 0.50)),
            with: .radialGradient(
                Gradient(colors: [
                    Color(hex: 0xD64012).opacity(0.34 * pulse),
                    Color(hex: 0x7A1B0A).opacity(0.20 * pulse),
                    Color.clear
                ]),
                center: CGPoint(x: width * 0.5, y: height * 0.82),
                startRadius: 0,
                endRadius: max(width, height) * 0.46
            )
        )

        drawCavernLayer(in: &context, width: width, height: height, depth: 0)
        drawCavernLayer(in: &context, width: width, height: height, depth: 1)
        drawCavernLayer(in: &context, width: width, height: height, depth: 2)
        drawPitAndLedge(in: &context, size: size)
        drawLavaCracks(in: &context, width: width, height: height)
        if showsFaintLight {
            drawFaintLight(in: &context, size: size)
        }
    }

    private func drawPitAndLedge(in context: inout GraphicsContext, size: CGSize) {
        let scale = min(size.width / 390, size.height / 780)
        let originX = (size.width - 390 * scale) / 2
        let originY = (size.height - 780 * scale) / 2
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: originX + x * scale, y: originY + y * scale)
        }

        let pulse = 0.68 + 0.32 * sin(elapsed * 1.25 + 0.4)

        var leftWall = Path()
        leftWall.move(to: p(-30, 450))
        leftWall.addLine(to: p(34, 462))
        leftWall.addLine(to: p(52, 512))
        leftWall.addLine(to: p(28, 558))
        leftWall.addLine(to: p(46, 610))
        leftWall.addLine(to: p(20, 668))
        leftWall.addLine(to: p(38, 730))
        leftWall.addLine(to: p(14, 800))
        leftWall.addLine(to: p(-30, 800))
        leftWall.closeSubpath()
        context.fill(
            leftWall,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x160B0C), Color(hex: 0x0A0607)]),
                startPoint: p(0, 450),
                endPoint: p(20, 790)
            )
        )

        var ledge = Path()
        ledge.move(to: p(112, 476))
        ledge.addLine(to: p(150, 468))
        ledge.addLine(to: p(196, 472))
        ledge.addLine(to: p(246, 466))
        ledge.addLine(to: p(300, 470))
        ledge.addLine(to: p(360, 463))
        ledge.addLine(to: p(420, 468))
        ledge.addLine(to: p(420, 660))
        ledge.addLine(to: p(374, 636))
        ledge.addLine(to: p(332, 642))
        ledge.addLine(to: p(292, 606))
        ledge.addLine(to: p(264, 616))
        ledge.addLine(to: p(226, 574))
        ledge.addLine(to: p(192, 584))
        ledge.addLine(to: p(162, 540))
        ledge.addLine(to: p(128, 546))
        ledge.addLine(to: p(112, 512))
        ledge.closeSubpath()
        context.fill(
            ledge,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x1A0D0E), Color(hex: 0x100809), Color(hex: 0x070405)]),
                startPoint: p(220, 464),
                endPoint: p(250, 650)
            )
        )

        var ledgeRim = Path()
        ledgeRim.move(to: p(112, 476))
        ledgeRim.addLine(to: p(150, 468))
        ledgeRim.addLine(to: p(196, 472))
        ledgeRim.addLine(to: p(246, 466))
        ledgeRim.addLine(to: p(300, 470))
        ledgeRim.addLine(to: p(360, 463))
        ledgeRim.addLine(to: p(420, 468))
        context.stroke(ledgeRim, with: .color(Color(hex: 0x050304)), style: StrokeStyle(lineWidth: max(2, 5 * scale), lineCap: .round, lineJoin: .round))
        var rimLight = ledgeRim
        context.stroke(rimLight, with: .color(Color(hex: 0xFF7A28).opacity(0.22 * pulse)), style: StrokeStyle(lineWidth: max(1, 2 * scale), lineCap: .round, lineJoin: .round))

        var frontRock = Path()
        frontRock.move(to: p(-30, 756))
        frontRock.addLine(to: p(58, 724))
        frontRock.addLine(to: p(116, 744))
        frontRock.addLine(to: p(196, 718))
        frontRock.addLine(to: p(278, 742))
        frontRock.addLine(to: p(344, 716))
        frontRock.addLine(to: p(420, 742))
        frontRock.addLine(to: p(420, 810))
        frontRock.addLine(to: p(-30, 810))
        frontRock.closeSubpath()
        context.fill(frontRock, with: .color(Color(hex: 0x080405)))
    }

    private func drawFaintLight(in context: inout GraphicsContext, size: CGSize) {
        let scale = min(size.width / 390, size.height / 780)
        let originX = (size.width - 390 * scale) / 2
        let originY = (size.height - 780 * scale) / 2
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: originX + x * scale, y: originY + y * scale)
        }

        let wake = smoothstep(0.9, 2.6, elapsed)
        let breathe = 0.78 + 0.22 * sin(elapsed * 1.4 + 0.7)
        let strength = 0.85 * wake * breathe
        guard strength > 0.01 else {
            return
        }

        let topCenter = p(216, -20)
        context.fill(
            Path(ellipseIn: CGRect(
                x: topCenter.x - 92 * scale,
                y: topCenter.y - 58 * scale,
                width: 184 * scale,
                height: 210 * scale
            )),
            with: .radialGradient(
                Gradient(colors: [
                    Color(hex: 0xFFEDC8).opacity(0.30 * strength),
                    Color(hex: 0xF4C894).opacity(0.12 * strength),
                    Color.clear
                ]),
                center: p(216, 46),
                startRadius: 0,
                endRadius: 120 * scale
            )
        )

        var shaft = Path()
        shaft.move(to: p(196, -20))
        shaft.addLine(to: p(236, -20))
        shaft.addLine(to: p(288, 430))
        shaft.addLine(to: p(150, 430))
        shaft.closeSubpath()
        context.fill(
            shaft,
            with: .linearGradient(
                Gradient(colors: [
                    Color(hex: 0xFFE9C4).opacity(0.22 * strength),
                    Color(hex: 0xFFD9A4).opacity(0.10 * strength),
                    Color.clear
                ]),
                startPoint: p(216, -20),
                endPoint: p(220, 420)
            )
        )
    }

    private func drawCavernLayer(
        in context: inout GraphicsContext,
        width: CGFloat,
        height: CGFloat,
        depth: Int
    ) {
        let phase = Double(depth) * 1.7
        let parallax = CGFloat(sin(elapsed * (0.16 + Double(depth) * 0.06) + phase)) * CGFloat(6 + depth * 7)

        let ceilingBase: CGFloat
        let ceilingAmp: CGFloat
        let ceilingTeeth: Int
        let ceilingSeed: Double
        let floorBase: CGFloat
        let floorAmp: CGFloat
        let floorTeeth: Int
        let floorSeed: Double
        let color: Color

        switch depth {
        case 0:
            ceilingBase = height * 0.20
            ceilingAmp = height * 0.08
            ceilingTeeth = 7
            ceilingSeed = 1.4
            floorBase = height * 0.80
            floorAmp = height * 0.05
            floorTeeth = 9
            floorSeed = 4.2
            color = Color(hex: 0x231012)
        case 1:
            ceilingBase = height * 0.09
            ceilingAmp = height * 0.10
            ceilingTeeth = 5
            ceilingSeed = 3.1
            floorBase = height * 0.875
            floorAmp = height * 0.06
            floorTeeth = 7
            floorSeed = 6.7
            color = Color(hex: 0x150B0D)
        default:
            ceilingBase = -height * 0.01
            ceilingAmp = height * 0.10
            ceilingTeeth = 3
            ceilingSeed = 8.3
            floorBase = height * 0.95
            floorAmp = height * 0.045
            floorTeeth = 5
            floorSeed = 10.9
            color = Color(hex: 0x070405)
        }

        let startX = -width * 0.25 + parallax * 1.4

        var ceiling = Path()
        ceiling.move(to: CGPoint(x: startX, y: -10))
        ceiling.addLine(to: CGPoint(x: startX, y: ceilingBase))
        let ceilingStep = (width * 1.5) / CGFloat(ceilingTeeth)
        for index in 0...ceilingTeeth {
            let x = startX + CGFloat(index) * ceilingStep
            let n = rockNoise(Double(index) * 1.9 + ceilingSeed + Double(depth) * 5.1)
            let y = ceilingBase + CGFloat(n) * ceilingAmp
            ceiling.addLine(to: CGPoint(x: x, y: y))
        }
        ceiling.addLine(to: CGPoint(x: startX + width * 1.5, y: -10))
        ceiling.closeSubpath()
        context.fill(ceiling, with: .color(color))

        var floor = Path()
        floor.move(to: CGPoint(x: startX, y: height + 10))
        floor.addLine(to: CGPoint(x: startX, y: floorBase))
        let floorStep = (width * 1.5) / CGFloat(floorTeeth)
        for index in 0...floorTeeth {
            let x = startX + CGFloat(index) * floorStep
            let n = rockNoise(Double(index) * 2.3 + floorSeed + Double(depth) * 4.7)
            let y = floorBase - CGFloat(n) * floorAmp
            floor.addLine(to: CGPoint(x: x, y: y))
        }
        floor.addLine(to: CGPoint(x: startX + width * 1.5, y: height + 10))
        floor.closeSubpath()
        context.fill(floor, with: .color(color))

        guard depth >= 1 else {
            return
        }

        let span: CGFloat = depth == 1 ? 0.17 : 0.13
        let roughness: CGFloat = depth == 1 ? 0.11 : 0.075
        let wallOffset = parallax * 1.2
        let leftWall = wallPath(
            width: width,
            height: height,
            left: true,
            span: span,
            roughness: roughness,
            seed: 2.2 + Double(depth) * 3.4,
            offset: wallOffset
        )
        let rightWall = wallPath(
            width: width,
            height: height,
            left: false,
            span: span,
            roughness: roughness,
            seed: 5.6 + Double(depth) * 3.4,
            offset: wallOffset
        )
        context.fill(leftWall, with: .color(color))
        context.fill(rightWall, with: .color(color))
    }

    private func wallPath(
        width: CGFloat,
        height: CGFloat,
        left: Bool,
        span: CGFloat,
        roughness: CGFloat,
        seed: Double,
        offset: CGFloat
    ) -> Path {
        var path = Path()
        let outerX: CGFloat = (left ? -width * 0.3 : width * 1.3) + offset
        let innerX: CGFloat = (left ? width * span : width * (1 - span)) + offset
        let direction: CGFloat = left ? 1 : -1
        let segments = 7
        let topY = -height * 0.05
        let bottomY = height * 1.05

        if left {
            path.move(to: CGPoint(x: outerX, y: topY))
            path.addLine(to: CGPoint(x: innerX, y: topY))
            for index in 0...segments {
                let t = Double(index) / Double(segments)
                let y = topY + CGFloat(t) * (bottomY - topY)
                let n = rockNoise(Double(index) * 1.8 + seed)
                let x = innerX + direction * (CGFloat(n) * width * roughness + CGFloat(sin(t * .pi)) * width * 0.04)
                path.addLine(to: CGPoint(x: x, y: y))
            }
            path.addLine(to: CGPoint(x: outerX, y: bottomY))
        } else {
            path.move(to: CGPoint(x: outerX, y: topY))
            path.addLine(to: CGPoint(x: outerX, y: bottomY))
            for index in stride(from: segments, through: 0, by: -1) {
                let t = Double(index) / Double(segments)
                let y = topY + CGFloat(t) * (bottomY - topY)
                let n = rockNoise(Double(index) * 1.8 + seed)
                let x = innerX + direction * (CGFloat(n) * width * roughness + CGFloat(sin(t * .pi)) * width * 0.04)
                path.addLine(to: CGPoint(x: x, y: y))
            }
            path.addLine(to: CGPoint(x: innerX, y: topY))
        }

        path.closeSubpath()
        return path
    }

    private func drawLavaCracks(in context: inout GraphicsContext, width: CGFloat, height: CGFloat) {
        let cracks: [[CGPoint]] = [
            [CGPoint(x: -0.08, y: 0.91), CGPoint(x: 0.10, y: 0.86), CGPoint(x: 0.18, y: 0.91), CGPoint(x: 0.31, y: 0.84), CGPoint(x: 0.40, y: 0.88)],
            [CGPoint(x: 0.54, y: 0.95), CGPoint(x: 0.63, y: 0.87), CGPoint(x: 0.74, y: 0.90), CGPoint(x: 0.84, y: 0.82), CGPoint(x: 1.08, y: 0.87)],
            [CGPoint(x: 0.02, y: 0.78), CGPoint(x: 0.10, y: 0.83), CGPoint(x: 0.13, y: 0.90)],
            [CGPoint(x: 0.86, y: 0.96), CGPoint(x: 0.80, y: 0.90), CGPoint(x: 0.83, y: 0.85)],
            [CGPoint(x: 0.28, y: 0.98), CGPoint(x: 0.36, y: 0.94), CGPoint(x: 0.46, y: 0.97)]
        ]

        for (index, points) in cracks.enumerated() {
            var path = Path()
            for (pointIndex, point) in points.enumerated() {
                let scaled = CGPoint(x: point.x * width, y: point.y * height)
                if pointIndex == 0 {
                    path.move(to: scaled)
                } else {
                    path.addLine(to: scaled)
                }
            }
            let pulse = 0.55 + 0.45 * (0.5 + 0.5 * sin(elapsed * 1.8 + Double(index) * 1.9))
            context.stroke(
                path,
                with: .color(Color(hex: 0xFF4A12).opacity(0.22 * pulse)),
                style: StrokeStyle(lineWidth: 18, lineCap: .round, lineJoin: .round)
            )
            context.stroke(
                path,
                with: .color(Color(hex: 0xFF7B1E).opacity(0.72 * pulse)),
                style: StrokeStyle(lineWidth: 5.0, lineCap: .round, lineJoin: .round)
            )
            context.stroke(
                path,
                with: .color(Color(hex: 0xFFE18A).opacity(0.9 * pulse)),
                style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round)
            )
        }
    }
}

private struct CloudSpec {
    let x: CGFloat
    let y: CGFloat
    let scale: CGFloat
    let color: Color
    let alpha: Double
    let phase: Double
}

private struct LaunchHeavenBackdropPainter {
    let state: LaunchSceneState

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let width = size.width
        let height = size.height
        let time = state.elapsed

        context.fill(
            Path { $0.addRect(CGRect(origin: .zero, size: size)) },
            with: .linearGradient(
                Gradient(colors: [
                    Color(hex: 0x080D1A),
                    Color(hex: 0x1C223A),
                    Color(hex: 0x46384A),
                    Color(hex: 0x8B5F4E),
                    Color(hex: 0xD99F62)
                ]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: height)
            )
        )

        let glowCenter = CGPoint(x: width * 0.50, y: height * 0.16)
        context.fill(
            Path(ellipseIn: CGRect(x: -width * 0.25, y: -height * 0.35, width: width * 1.5, height: height * 0.95)),
            with: .radialGradient(
                Gradient(colors: [
                    Color(hex: 0xFFE7B0).opacity(0.9),
                    Color(hex: 0xF6B36C).opacity(0.45),
                    Color(hex: 0x9A5A4C).opacity(0.12),
                    Color.clear
                ]),
                center: glowCenter,
                startRadius: 5,
                endRadius: max(width, height) * 0.55
            )
        )

        drawClouds(in: &context, width: width, height: height, time: time)
        drawRays(in: &context, width: width, height: height, time: time, amount: state.rayAmount)
    }

    private func drawClouds(in context: inout GraphicsContext, width: CGFloat, height: CGFloat, time: Double) {
        let specs: [CloudSpec] = [
            CloudSpec(x: 0.12, y: 0.22, scale: 1.0, color: Color(hex: 0x8E86A8), alpha: 0.34, phase: 0.3),
            CloudSpec(x: 0.82, y: 0.18, scale: 1.15, color: Color(hex: 0xB09CB8), alpha: 0.32, phase: 1.7),
            CloudSpec(x: 0.34, y: 0.36, scale: 1.45, color: Color(hex: 0xD9B5AE), alpha: 0.30, phase: 2.9),
            CloudSpec(x: 0.70, y: 0.43, scale: 1.65, color: Color(hex: 0xF0CBB0), alpha: 0.27, phase: 4.1),
            CloudSpec(x: 0.10, y: 0.56, scale: 1.95, color: Color(hex: 0xE4BCA8), alpha: 0.22, phase: 5.3),
            CloudSpec(x: 0.90, y: 0.60, scale: 2.1, color: Color(hex: 0xF6D5AE), alpha: 0.23, phase: 0.9)
        ]

        let parting = smoothstep(2.0, 4.6, time)

        for (index, cloud) in specs.enumerated() {
            let drift = CGFloat(
                sin(time * 0.16 + cloud.phase) * 0.035 + sin(time * 0.09 + cloud.phase * 1.7) * 0.02
            )
            let spread = (cloud.x - 0.47) * CGFloat(0.15 + 0.5 * parting)
            let centerX = (cloud.x + drift + spread) * width
            let centerY = cloud.y * height

            for puff in 0..<5 {
                let seed = Double(index) * 7.1 + Double(puff) * 2.3
                let px = centerX + CGFloat(hash01(seed) - 0.5) * width * 0.20 * cloud.scale
                let py = centerY + CGFloat(hash01(seed + 4.9) - 0.5) * height * 0.075 * cloud.scale
                let puffWidth = width * 0.25 * cloud.scale * CGFloat(0.65 + hash01(seed + 2.7) * 0.6)
                let puffHeight = puffWidth * 0.42
                let rect = CGRect(
                    x: px - puffWidth / 2,
                    y: py - puffHeight / 2,
                    width: puffWidth,
                    height: puffHeight
                )
                context.fill(
                    Path(ellipseIn: rect),
                    with: .radialGradient(
                        Gradient(colors: [
                            cloud.color.opacity(cloud.alpha),
                            cloud.color.opacity(cloud.alpha * 0.55),
                            cloud.color.opacity(0)
                        ]),
                        center: CGPoint(x: px, y: py),
                        startRadius: 0,
                        endRadius: puffWidth * 0.55
                    )
                )
            }
        }
    }

    private func drawRays(
        in context: inout GraphicsContext,
        width: CGFloat,
        height: CGFloat,
        time: Double,
        amount: Double
    ) {
        guard amount > 0.01 else {
            return
        }

        let origin = CGPoint(x: width * 0.50, y: -height * 0.08)
        let angles: [Double] = [-0.52, -0.34, -0.17, 0.0, 0.18, 0.35, 0.54]
        let reach = max(width, height) * 1.35

        for (index, angle) in angles.enumerated() {
            let halfWidth = 0.045 + Double(index % 3) * 0.02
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
            let mid = CGPoint(
                x: origin.x + reach * CGFloat(sin(angle)),
                y: origin.y + reach * CGFloat(cos(angle))
            )

            var beam = Path()
            beam.move(to: origin)
            beam.addLine(to: p1)
            beam.addLine(to: p2)
            beam.closeSubpath()

            let shimmer = 0.72 + 0.28 * sin(time * 1.6 + Double(index) * 1.3)
            context.fill(
                beam,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFE8B0).opacity(0.36 * amount * shimmer),
                        Color(hex: 0xFFD08A).opacity(0.13 * amount * shimmer),
                        Color.clear
                    ]),
                    startPoint: origin,
                    endPoint: mid
                )
            )
        }
    }
}

private enum LaunchFireLayer {
    case back
    case front
}

private struct LaunchFireCanvas: View {
    let state: LaunchSceneState
    let layer: LaunchFireLayer

    var body: some View {
        Canvas { context, size in
            let painter = LaunchFirePainter(state: state, layer: layer)
            painter.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct LaunchFirePainter {
    let state: LaunchSceneState
    let layer: LaunchFireLayer

    private var elapsed: Double {
        state.elapsed
    }

    func draw(in context: inout GraphicsContext, size: CGSize) {
        context.transform = designTransform(for: size)

        switch layer {
        case .back:
            drawGroundGlow(in: &context)
            drawSmoke(in: &context)
            drawFlames(in: &context, front: false)
        case .front:
            drawFlames(in: &context, front: true)
        }
    }

    private func drawGroundGlow(in context: inout GraphicsContext) {
        let fireLight = CGFloat(state.fireLight)
        let heavenLight = CGFloat(state.heavenLight)

        if fireLight > 0.01 {
            context.fill(
                Path(ellipseIn: CGRect(x: 18, y: 600, width: 354, height: 190)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(hex: 0xFF7A24).opacity(0.5 * fireLight),
                        Color(hex: 0xD43A12).opacity(0.22 * fireLight),
                        Color.clear
                    ]),
                    center: CGPoint(x: 195, y: 700),
                    startRadius: 0,
                    endRadius: 176
                )
            )
        }

        if heavenLight > 0.01 {
            context.fill(
                Path(ellipseIn: CGRect(x: 10, y: 330, width: 370, height: 250)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFE2A6).opacity(0.34 * heavenLight),
                        Color(hex: 0xF7B86A).opacity(0.12 * heavenLight),
                        Color.clear
                    ]),
                    center: CGPoint(x: 195, y: 452),
                    startRadius: 0,
                    endRadius: 186
                )
            )
        }
    }

    private func drawSmoke(in context: inout GraphicsContext) {
        let amount = state.smokeAmount
        guard amount > 0.01 else {
            return
        }

        for index in 0..<8 {
            let seed = Double(index) * 2.31 + 0.7
            let speed = 0.12 + hash01(seed) * 0.05
            let phase = fract(elapsed * speed + Double(index) * 0.137)
            let fade = sin(phase * .pi)
            let xBase: CGFloat = CGFloat(72 + hash01(seed + 1.0) * 246)
            let x = xBase + CGFloat(sin(elapsed * 0.55 + seed) * 24.0 + (valueNoise(elapsed * 0.35 + seed) - 0.5) * 50.0)
            let y = 690 - CGFloat(phase) * 410
            let puffWidth = CGFloat(116 + hash01(seed + 2.0) * 132)
            let puffHeight = puffWidth * 0.5
            let alpha = amount * (0.16 + 0.10 * hash01(seed + 3.0)) * fade
            guard alpha > 0.004 else {
                continue
            }

            let baseColor = index % 2 == 0 ? Color(hex: 0x5A4742) : Color(hex: 0x8A5B45)
            let center = CGPoint(x: x, y: y)
            let rect = CGRect(x: x - puffWidth / 2, y: y - puffHeight / 2, width: puffWidth, height: puffHeight)
            context.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [
                        baseColor.opacity(alpha),
                        baseColor.opacity(alpha * 0.5),
                        baseColor.opacity(0)
                    ]),
                    center: center,
                    startRadius: 0,
                    endRadius: puffWidth * 0.55
                )
            )
        }
    }

    private func drawFlames(in context: inout GraphicsContext, front: Bool) {
        let intensity = state.fireIntensity
        guard intensity > 0.01 else {
            return
        }

        let flames: [(x: CGFloat, baseY: CGFloat, width: CGFloat, height: CGFloat, seed: Double)] = front
            ? [
                (56, 754, 64, 92, 1.4),
                (102, 758, 58, 82, 3.1),
                (152, 760, 62, 96, 5.2),
                (196, 760, 70, 110, 7.4),
                (242, 760, 60, 92, 9.3),
                (288, 756, 58, 86, 11.2),
                (332, 752, 64, 94, 13.1)
            ]
            : [
                (48, 738, 96, 246, 0.8),
                (92, 744, 88, 210, 2.6),
                (136, 748, 78, 160, 4.4),
                (190, 750, 86, 136, 12.1),
                (232, 748, 78, 166, 6.2),
                (280, 744, 88, 214, 8.1),
                (328, 738, 98, 250, 10.4)
            ]

        for flame in flames {
            let flicker = 0.84 + 0.28 * valueNoise(elapsed * 2.2 + flame.seed * 1.7)
            let height = flame.height * CGFloat(intensity * flicker)
            let width = flame.width * CGFloat(0.86 + 0.18 * valueNoise(elapsed * 1.6 + flame.seed * 2.3 + 4.2))
            guard height > 4 else {
                continue
            }

            let baseY = flame.baseY
            let outer = flamePath(
                cx: flame.x,
                baseY: baseY,
                width: width,
                height: height,
                time: elapsed,
                seed: flame.seed
            )
            context.fill(
                outer,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(hex: 0x360504).opacity(0.55 * intensity),
                        Color(hex: 0x7F1108).opacity(0.85 * intensity),
                        Color(hex: 0xD63810).opacity(0.94 * intensity),
                        Color(hex: 0xFF8A22).opacity(0.95 * intensity)
                    ]),
                    startPoint: CGPoint(x: flame.x, y: baseY - height),
                    endPoint: CGPoint(x: flame.x, y: baseY)
                )
            )

            let innerHeight = height * 0.62
            let innerWidth = width * 0.56
            let inner = flamePath(
                cx: flame.x,
                baseY: baseY - height * 0.05,
                width: innerWidth,
                height: innerHeight,
                time: elapsed,
                seed: flame.seed + 3.7
            )
            context.fill(
                inner,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFB23E).opacity(0.25 * intensity),
                        Color(hex: 0xFFC857).opacity(0.85 * intensity),
                        Color(hex: 0xFFE9A6).opacity(0.95 * intensity),
                        Color(hex: 0xFFF8DE).opacity(0.98 * intensity)
                    ]),
                    startPoint: CGPoint(x: flame.x, y: baseY - height),
                    endPoint: CGPoint(x: flame.x, y: baseY)
                )
            )
        }
    }
}

private struct LaunchPersonCanvas: View {
    let state: LaunchSceneState

    var body: some View {
        Canvas { context, size in
            let painter = LaunchPersonPainter(state: state)
            painter.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct PersonPose {
    var head: CGPoint
    var shoulder: CGPoint
    var hip: CGPoint
    var hem: CGPoint
    var halfShoulder: CGFloat
    var halfHem: CGFloat
}

private struct ArmPose {
    let leftShoulder: CGPoint
    let leftControl: CGPoint
    let leftHand: CGPoint
    let rightShoulder: CGPoint
    let rightControl: CGPoint
    let rightHand: CGPoint
}

private enum HairLayer {
    case back
    case front
}

private struct LaunchPersonPainter {
    let state: LaunchSceneState
    private let ledgeLipY: CGFloat = 466

    private var elapsed: Double {
        state.elapsed
    }

    func draw(in context: inout GraphicsContext, size: CGSize) {
        context.transform = designTransform(for: size)

        let time = elapsed
        let currentPose = pose(at: time)
        let arms = armPose(at: time, pose: currentPose)
        let fireLight = CGFloat(state.fireLight)
        let heavenLight = CGFloat(state.heavenLight)
        let burn = CGFloat(state.burnAmount)
        let scream = CGFloat(state.screamAmount)

        if currentPose.hem.y < 530 {
            let center = CGPoint(x: currentPose.hem.x, y: currentPose.hem.y + 1)
            context.fill(
                Path(ellipseIn: CGRect(x: center.x - 76, y: center.y - 10, width: 152, height: 24)),
                with: .radialGradient(
                    Gradient(colors: [Color.black.opacity(0.55), Color.black.opacity(0)]),
                    center: center,
                    startRadius: 0,
                    endRadius: 76
                )
            )
        }

        drawNeck(in: &context, pose: currentPose, fireLight: fireLight, heavenLight: heavenLight)
        drawRobe(in: &context, pose: currentPose, fireLight: fireLight, heavenLight: heavenLight)
        drawCharredHem(in: &context, pose: currentPose, burn: burn, time: time)
        drawRobeFolds(in: &context, pose: currentPose, fireLight: fireLight, heavenLight: heavenLight)
        drawRobeRim(in: &context, pose: currentPose, fireLight: fireLight, heavenLight: heavenLight)
        drawHair(in: &context, pose: currentPose, layer: .back, fireLight: fireLight, heavenLight: heavenLight, burn: burn, scream: scream)
        drawArm(in: &context, shoulder: arms.leftShoulder, control: arms.leftControl, hand: arms.leftHand, fireLight: fireLight, heavenLight: heavenLight, burn: burn)
        drawHead(in: &context, center: currentPose.head, fireLight: fireLight, heavenLight: heavenLight, scream: scream)
        drawHair(in: &context, pose: currentPose, layer: .front, fireLight: fireLight, heavenLight: heavenLight, burn: burn, scream: scream)
        drawArm(in: &context, shoulder: arms.rightShoulder, control: arms.rightControl, hand: arms.rightHand, fireLight: fireLight, heavenLight: heavenLight, burn: burn)
        drawBurnFissures(in: &context, pose: currentPose, arms: arms, burn: burn, scream: scream)
    }

    private func climbC(at time: Double) -> Double {
        0.55 * smoothstep(0.12, 0.72, time) + 0.45 * smoothstep(0.78, 1.45, time)
    }

    private func hangPose(c: Double) -> PersonPose {
        let cc = CGFloat(c)
        let cx: CGFloat = 184 + 4 * cc
        return PersonPose(
            head: CGPoint(x: cx - 1, y: 510 - 26 * cc),
            shoulder: CGPoint(x: cx, y: 545 - 28 * cc),
            hip: CGPoint(x: cx, y: 635 - 27 * cc),
            hem: CGPoint(x: cx, y: 745 - 26 * cc),
            halfShoulder: 36,
            halfHem: 47
        )
    }

    private func pose(at time: Double) -> PersonPose {
        if state.isYes {
            let haul = smoothstep(1.55, 2.35, time)
            let stand = smoothstep(2.35, 3.45, time)
            let hangingTop = hangPose(c: 1)
            let crouch = PersonPose(
                head: CGPoint(x: 199, y: 304),
                shoulder: CGPoint(x: 198, y: 344),
                hip: CGPoint(x: 196, y: 414),
                hem: CGPoint(x: 195, y: 470),
                halfShoulder: 36,
                halfHem: 49
            )
            let standing = PersonPose(
                head: CGPoint(x: 195, y: 190),
                shoulder: CGPoint(x: 195, y: 234),
                hip: CGPoint(x: 195, y: 385),
                hem: CGPoint(x: 195, y: 470),
                halfShoulder: 37,
                halfHem: 49
            )

            var p: PersonPose
            if time <= 1.55 {
                p = hangPose(c: climbC(at: time))
            } else {
                let hauled = lerpPose(hangingTop, crouch, CGFloat(haul))
                p = lerpPose(hauled, standing, CGFloat(stand))
            }

            let breath = sin(time * 1.45)
            let breathWeight = 0.7 + 0.5 * stand
            p.shoulder.y -= CGFloat(breath * breathWeight)
            p.head.y -= CGFloat(breath * breathWeight * 0.7)
            let look = smoothstep(4.15, 5.3, time)
            p.head.y -= CGFloat(look) * 5.0
            p.head.x += CGFloat(look) * 1.5
            return p
        } else {
            let c0 = climbC(at: time)
            let slip = smoothstep(1.5, 2.05, time)
            let remaining = max(0.05, c0 * (1.0 - slip * 0.95))
            var p = hangPose(c: remaining)
            let reach = smoothstep(2.0, 2.65, time)
            let writhe = sin(time * 4.9) * reach
            p.shoulder.x += CGFloat(4.8 * writhe)
            p.shoulder.y -= CGFloat(3.0 * reach)
            p.hip.x -= CGFloat(3.2 * writhe)
            p.hem.x -= CGFloat(2.6 * writhe)
            p.head.x = p.shoulder.x - 1.0 + CGFloat(3.0 * reach + 2.0 * writhe)
            p.head.y -= CGFloat(8.0 * reach) + CGFloat(cos(time * 4.9) * 1.8 * reach)
            return p
        }
    }

    private func lerpPose(_ a: PersonPose, _ b: PersonPose, _ t: CGFloat) -> PersonPose {
        PersonPose(
            head: mixPoint(a.head, b.head, t),
            shoulder: mixPoint(a.shoulder, b.shoulder, t),
            hip: mixPoint(a.hip, b.hip, t),
            hem: mixPoint(a.hem, b.hem, t),
            halfShoulder: a.halfShoulder + (b.halfShoulder - a.halfShoulder) * t,
            halfHem: a.halfHem + (b.halfHem - a.halfHem) * t
        )
    }

    private func armPose(at time: Double, pose: PersonPose) -> ArmPose {
        let shoulderL = CGPoint(x: pose.shoulder.x - pose.halfShoulder + 4, y: pose.shoulder.y + 15)
        let shoulderR = CGPoint(x: pose.shoulder.x + pose.halfShoulder - 4, y: pose.shoulder.y + 15)

        if state.isYes {
            let haul = smoothstep(1.55, 2.35, time)
            let stand = smoothstep(2.35, 3.45, time)
            let wipe = smoothstep(3.55, 4.15, time) * (1.0 - smoothstep(4.75, 5.35, time))
            let climbActive = 1.0 - smoothstep(1.35, 1.6, time)

            let liftL = max(0.0, sin(time * 7.4)) * 7.0 * climbActive
            let liftR = max(0.0, sin(time * 7.4 + .pi)) * 7.0 * climbActive
            let gripL = CGPoint(x: 204 - 2 * CGFloat(liftL / 7.0), y: ledgeLipY - CGFloat(liftL))
            let gripR = CGPoint(x: 229 + 2 * CGFloat(liftR / 7.0), y: ledgeLipY - CGFloat(liftR))
            let gripControlL = CGPoint(x: shoulderL.x - 18, y: shoulderL.y - 46)
            let gripControlR = CGPoint(x: shoulderR.x + 20, y: shoulderR.y - 46)

            let crouchHandL = CGPoint(x: pose.hem.x - 30, y: 461)
            let crouchHandR = CGPoint(x: pose.hem.x + 32, y: 461)
            let crouchControlL = CGPoint(x: pose.shoulder.x - 38, y: pose.shoulder.y + 54)
            let crouchControlR = CGPoint(x: pose.shoulder.x + 40, y: pose.shoulder.y + 54)

            let restHandL = CGPoint(x: pose.hem.x - pose.halfHem + 4, y: pose.hip.y + 4)
            let restHandR = CGPoint(x: pose.hem.x + pose.halfHem - 4, y: pose.hip.y + 4)
            let restControlL = CGPoint(x: shoulderL.x - 10, y: shoulderL.y + 58)
            let restControlR = CGPoint(x: shoulderR.x + 10, y: shoulderR.y + 58)

            let h = CGFloat(haul)
            let s = CGFloat(stand)
            var handL = mixPoint(mixPoint(gripL, crouchHandL, h), restHandL, s)
            var controlL = mixPoint(mixPoint(gripControlL, crouchControlL, h), restControlL, s)
            var handR = mixPoint(mixPoint(gripR, crouchHandR, h), restHandR, s)
            var controlR = mixPoint(mixPoint(gripControlR, crouchControlR, h), restControlR, s)

            let w = CGFloat(wipe)
            let wipeHand = CGPoint(
                x: pose.head.x + 12 + CGFloat(sin(time * 11.5)) * 3.2,
                y: pose.head.y - 9 + CGFloat(sin(time * 9.0)) * 1.6
            )
            let wipeControl = CGPoint(x: pose.shoulder.x + pose.halfShoulder + 19, y: pose.shoulder.y - 18)
            handR = mixPoint(handR, wipeHand, w)
            controlR = mixPoint(controlR, wipeControl, w)

            return ArmPose(
                leftShoulder: shoulderL,
                leftControl: controlL,
                leftHand: handL,
                rightShoulder: shoulderR,
                rightControl: controlR,
                rightHand: handR
            )
        } else {
            let release = smoothstep(1.5, 1.95, time)
            let reach = smoothstep(2.0, 2.7, time)
            let climbActive = 1.0 - smoothstep(1.35, 1.6, time)

            let liftL = max(0.0, sin(time * 7.4)) * 7.0 * climbActive
            let liftR = max(0.0, sin(time * 7.4 + .pi)) * 7.0 * climbActive
            let gripL = CGPoint(x: 204 - 2 * CGFloat(liftL / 7.0), y: ledgeLipY - CGFloat(liftL))
            let gripR = CGPoint(x: 229 + 2 * CGFloat(liftR / 7.0), y: ledgeLipY - CGFloat(liftR))
            let gripControlL = CGPoint(x: shoulderL.x - 18, y: shoulderL.y - 46)
            let gripControlR = CGPoint(x: shoulderR.x + 20, y: shoulderR.y - 46)

            let writhe = CGFloat(sin(time * 4.9))
            let releaseHandL = CGPoint(
                x: pose.shoulder.x - 36 + writhe * 6,
                y: pose.shoulder.y - 6 + CGFloat(sin(time * 8.7)) * 9
            )
            let releaseControlL = CGPoint(x: shoulderL.x - 26, y: shoulderL.y - 4)
            let releaseHandR = CGPoint(
                x: pose.shoulder.x + 24 + writhe * 5,
                y: pose.shoulder.y - 44 + CGFloat(sin(time * 7.3)) * 8
            )
            let releaseControlR = CGPoint(x: shoulderR.x + 24, y: shoulderR.y - 28)

            let chestHandL = CGPoint(
                x: pose.shoulder.x - 22 + writhe * 4,
                y: pose.shoulder.y + 30 + CGFloat(cos(time * 4.9)) * 4
            )
            let chestControlL = CGPoint(x: shoulderL.x - 22, y: shoulderL.y + 18)
            let lightReachR = CGPoint(
                x: pose.shoulder.x + 31 + writhe * 6,
                y: pose.shoulder.y - 154 + CGFloat(sin(time * 4.2)) * 7
            )
            let lightReachControlR = CGPoint(x: shoulderR.x + 36, y: shoulderR.y - 76)

            let r = CGFloat(release)
            let t = CGFloat(reach)
            let handLa = mixPoint(releaseHandL, chestHandL, t)
            let controlLa = mixPoint(releaseControlL, chestControlL, t)
            let handRa = mixPoint(releaseHandR, lightReachR, t)
            let controlRa = mixPoint(releaseControlR, lightReachControlR, t)

            return ArmPose(
                leftShoulder: shoulderL,
                leftControl: mixPoint(gripControlL, controlLa, r),
                leftHand: mixPoint(gripL, handLa, r),
                rightShoulder: shoulderR,
                rightControl: mixPoint(gripControlR, controlRa, r),
                rightHand: mixPoint(gripR, handRa, r)
            )
        }
    }

    private func drawHair(
        in context: inout GraphicsContext,
        pose: PersonPose,
        layer: HairLayer,
        fireLight: CGFloat,
        heavenLight: CGFloat,
        burn: CGFloat,
        scream: CGFloat
    ) {
        let time = elapsed
        let lagged = self.pose(at: max(0.0, time - 0.14))

        let waistNow = CGPoint(x: pose.hip.x, y: pose.hip.y + 4)
        let waistLagged = CGPoint(x: lagged.hip.x, y: lagged.hip.y + 4)
        let shoulderNow = CGPoint(x: pose.shoulder.x, y: pose.shoulder.y + 8)
        let shoulderLagged = CGPoint(x: lagged.shoulder.x, y: lagged.shoulder.y + 8)
        let waist = dampedHairPoint(waistNow, lagged: waistLagged, weight: 0.62, limit: 10)
        let shoulder = dampedHairPoint(shoulderNow, lagged: shoulderLagged, weight: 0.60, limit: 8)

        let heat = CGFloat(state.isYes ? state.fireIntensity : 1.0)
        let calm = CGFloat(state.isYes ? state.heavenLight : 0.0)
        let head = pose.head

        func endOffset(_ phase: CGFloat) -> CGPoint {
            let fireAngle = CGFloat(2.0 * Double.pi * time / 3.0) + phase
            let fireX = sin(fireAngle) * 4.6 * heat
            let fireY = -(2.8 + 2.4 * sin(fireAngle + 0.45)) * heat
            let calmAngle = CGFloat(time * 1.15) + phase * 0.8
            let calmX = sin(calmAngle) * 2.0 * calm
            let calmY = (-1.1 + sin(calmAngle + 0.9)) * calm
            return CGPoint(x: fireX + calmX, y: fireY + calmY)
        }

        if layer == .back {
            let root = CGPoint(x: head.x, y: head.y - 20)
            let c1 = CGPoint(x: head.x + 1.0, y: head.y + 22)
            let c2 = CGPoint(x: shoulder.x - 2, y: waist.y - (waist.y - shoulder.y) * 0.42)
            let backOffset = endOffset(0.55)
            let end = CGPoint(x: waist.x + backOffset.x, y: waist.y + backOffset.y)
            drawHairSection(
                in: &context,
                root: root,
                c1: c1,
                c2: c2,
                end: end,
                rootWidth: 27,
                midWidth: 48,
                endWidth: 11,
                fireLight: fireLight,
                heavenLight: heavenLight,
                burn: burn,
                time: time,
                phase: 0.55
            )
            return
        }

        let leftRoot = CGPoint(x: head.x - 12, y: head.y - 11)
        let leftC1 = CGPoint(x: head.x - 23, y: head.y + 24)
        let leftC2 = CGPoint(
            x: shoulder.x - pose.halfShoulder * 0.50,
            y: shoulder.y + (waist.y - shoulder.y) * 0.60
        )
        let leftOffset = endOffset(-0.35)
        let leftEnd = CGPoint(x: waist.x - 25 + leftOffset.x * 0.9, y: waist.y - 2 + leftOffset.y * 0.9)
        drawHairSection(
            in: &context,
            root: leftRoot,
            c1: leftC1,
            c2: leftC2,
            end: leftEnd,
            rootWidth: 14,
            midWidth: 24,
            endWidth: 6,
            fireLight: fireLight,
            heavenLight: heavenLight,
            burn: burn * 0.6,
            time: time,
            phase: -0.35
        )

        let rightRoot = CGPoint(x: head.x + 12, y: head.y - 11)
        let rightC1 = CGPoint(x: head.x + 23, y: head.y + 24)
        let rightC2 = CGPoint(
            x: shoulder.x + pose.halfShoulder * 0.50,
            y: shoulder.y + (waist.y - shoulder.y) * 0.60
        )
        let rightOffset = endOffset(1.15)
        let rightEnd = CGPoint(x: waist.x + 25 + rightOffset.x * 0.9, y: waist.y - 2 + rightOffset.y * 0.9)
        drawHairSection(
            in: &context,
            root: rightRoot,
            c1: rightC1,
            c2: rightC2,
            end: rightEnd,
            rootWidth: 14,
            midWidth: 24,
            endWidth: 6,
            fireLight: fireLight,
            heavenLight: heavenLight,
            burn: burn * 0.6,
            time: time,
            phase: 1.15
        )
    }

    private func drawHairSection(
        in context: inout GraphicsContext,
        root: CGPoint,
        c1: CGPoint,
        c2: CGPoint,
        end: CGPoint,
        rootWidth: CGFloat,
        midWidth: CGFloat,
        endWidth: CGFloat,
        fireLight: CGFloat,
        heavenLight: CGFloat,
        burn: CGFloat,
        time: Double,
        phase: CGFloat
    ) {
        let ribbon = hairRibbonPath(
            root: root,
            c1: c1,
            c2: c2,
            end: end,
            rootWidth: rootWidth,
            midWidth: midWidth,
            endWidth: endWidth
        )

        context.fill(
            ribbon,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x0A080D), Color(hex: 0x0B080D), Color(hex: 0x140D13)]),
                startPoint: root,
                endPoint: end
            )
        )

        if fireLight > 0.01 {
            context.fill(
                ribbon,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color(hex: 0x8A3B20).opacity(0.16 * fireLight),
                        Color(hex: 0xFFB05A).opacity(0.26 * fireLight)
                    ]),
                    startPoint: c1,
                    endPoint: end
                )
            )
        }

        if heavenLight > 0.01 {
            context.fill(
                ribbon,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFD8A0).opacity(0.20 * heavenLight),
                        Color(hex: 0xE8B174).opacity(0.08 * heavenLight),
                        Color.clear
                    ]),
                    startPoint: root,
                    endPoint: CGPoint(x: end.x, y: root.y + (end.y - root.y) * 0.62)
                )
            )
        }

        let warmth = max(fireLight, heavenLight)
        if warmth > 0.01 {
            let sheenOffset = midWidth * 0.16

            var sheen = Path()
            sheen.move(to: CGPoint(x: root.x - rootWidth * 0.16, y: root.y + (end.y - root.y) * 0.12))
            sheen.addCurve(
                to: CGPoint(x: end.x - endWidth * 0.14, y: end.y - (end.y - root.y) * 0.06),
                control1: CGPoint(x: c1.x - sheenOffset, y: c1.y),
                control2: CGPoint(x: c2.x - sheenOffset, y: c2.y)
            )
            context.stroke(
                sheen,
                with: .color(Color(hex: 0xFFC17A).opacity(0.20 * Double(warmth))),
                style: StrokeStyle(lineWidth: 1.8, lineCap: .round)
            )

            var sheen2 = Path()
            sheen2.move(to: CGPoint(x: root.x + rootWidth * 0.18, y: root.y + (end.y - root.y) * 0.18))
            sheen2.addCurve(
                to: CGPoint(x: end.x + endWidth * 0.15, y: end.y - (end.y - root.y) * 0.10),
                control1: CGPoint(x: c1.x + sheenOffset * 0.7, y: c1.y),
                control2: CGPoint(x: c2.x + sheenOffset * 0.7, y: c2.y)
            )
            context.stroke(
                sheen2,
                with: .color(Color(hex: 0xFFB36B).opacity(0.10 * Double(warmth))),
                style: StrokeStyle(lineWidth: 1.4, lineCap: .round)
            )
        }

        if burn > 0.02 {
            let flicker = 0.78 + 0.22 * sin(time * 2.1 + Double(phase))
            let glow = Double(burn) * flicker
            let radius = max(2.4, endWidth * 0.45)
            context.fill(
                Path(ellipseIn: CGRect(
                    x: end.x - radius * 3.4,
                    y: end.y - radius * 3.4,
                    width: radius * 6.8,
                    height: radius * 6.8
                )),
                with: .color(Color(hex: 0xFF651E).opacity(0.16 * glow))
            )
            context.fill(
                Path(ellipseIn: CGRect(
                    x: end.x - radius * 0.55,
                    y: end.y - radius * 0.55,
                    width: radius * 1.1,
                    height: radius * 1.1
                )),
                with: .color(Color(hex: 0xFFD07A).opacity(min(0.85, 0.75 * glow)))
            )
        }
    }

    private func drawNeck(
        in context: inout GraphicsContext,
        pose: PersonPose,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        let neckRect = CGRect(
            x: pose.head.x - 8,
            y: pose.head.y + 15,
            width: 16,
            height: max(10, pose.shoulder.y - pose.head.y - 8)
        )
        let neck = Path(roundedRect: neckRect, cornerRadius: 8, style: .continuous)
        let start = CGPoint(x: pose.head.x, y: pose.head.y + 15)
        let end = CGPoint(x: pose.head.x, y: pose.shoulder.y + 6)

        context.fill(
            neck,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x120C14), Color(hex: 0x2A191E)]),
                startPoint: start,
                endPoint: end
            )
        )
        if fireLight > 0.01 {
            context.fill(
                neck,
                with: .linearGradient(
                    Gradient(colors: [Color.clear, Color(hex: 0xA34D29).opacity(0.7 * fireLight)]),
                    startPoint: start,
                    endPoint: end
                )
            )
        }
        if heavenLight > 0.01 {
            context.fill(
                neck,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0xFFE4B2).opacity(0.55 * heavenLight), Color.clear]),
                    startPoint: start,
                    endPoint: end
                )
            )
        }
    }

    private func robePath(for pose: PersonPose) -> Path {
        let leftShoulder = CGPoint(x: pose.shoulder.x - pose.halfShoulder, y: pose.shoulder.y + 5)
        let rightShoulder = CGPoint(x: pose.shoulder.x + pose.halfShoulder, y: pose.shoulder.y + 5)
        let neckTop = CGPoint(x: pose.shoulder.x, y: pose.shoulder.y - 6)
        let leftHem = CGPoint(x: pose.hem.x - pose.halfHem, y: pose.hem.y)
        let rightHem = CGPoint(x: pose.hem.x + pose.halfHem, y: pose.hem.y)
        let torsoRise = max(20, pose.hip.y - pose.shoulder.y)
        let skirtRise = max(20, pose.hem.y - pose.hip.y)

        var robe = Path()
        robe.move(to: leftShoulder)
        robe.addCurve(
            to: neckTop,
            control1: CGPoint(x: leftShoulder.x + pose.halfShoulder * 0.16, y: pose.shoulder.y - 3),
            control2: CGPoint(x: pose.shoulder.x - pose.halfShoulder * 0.34, y: pose.shoulder.y - 6)
        )
        robe.addCurve(
            to: rightShoulder,
            control1: CGPoint(x: pose.shoulder.x + pose.halfShoulder * 0.34, y: pose.shoulder.y - 6),
            control2: CGPoint(x: rightShoulder.x - pose.halfShoulder * 0.16, y: pose.shoulder.y - 3)
        )
        robe.addCurve(
            to: rightHem,
            control1: CGPoint(x: rightShoulder.x + 8, y: pose.shoulder.y + torsoRise * 0.55),
            control2: CGPoint(x: rightHem.x + 5, y: pose.hem.y - skirtRise * 0.55)
        )
        robe.addQuadCurve(to: leftHem, control: CGPoint(x: pose.hem.x, y: pose.hem.y + 8))
        robe.addCurve(
            to: leftShoulder,
            control1: CGPoint(x: leftHem.x - 5, y: pose.hem.y - skirtRise * 0.55),
            control2: CGPoint(x: leftShoulder.x - 8, y: pose.shoulder.y + torsoRise * 0.55)
        )
        robe.closeSubpath()
        return robe
    }

    private func drawRobe(
        in context: inout GraphicsContext,
        pose: PersonPose,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        let robe = robePath(for: pose)
        let top = pose.shoulder
        let bottom = pose.hem

        context.fill(
            robe,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x0D0A12), Color(hex: 0x18111B), Color(hex: 0x24151B)]),
                startPoint: top,
                endPoint: bottom
            )
        )

        if fireLight > 0.01 {
            context.fill(
                robe,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color(hex: 0x7A2E18).opacity(0.32 * fireLight),
                        Color(hex: 0xD96524).opacity(0.76 * fireLight),
                        Color(hex: 0xFFC15C).opacity(0.9 * fireLight)
                    ]),
                    startPoint: CGPoint(x: top.x, y: top.y + 24),
                    endPoint: bottom
                )
            )
            context.fill(
                robe,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color.clear,
                        Color(hex: 0xFF8C3A).opacity(0.30 * fireLight)
                    ]),
                    startPoint: CGPoint(x: pose.hem.x - pose.halfHem, y: pose.hem.y - 120),
                    endPoint: CGPoint(x: pose.hem.x + pose.halfHem, y: pose.hem.y - 20)
                )
            )
        }

        if heavenLight > 0.01 {
            context.fill(
                robe,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFE3AA).opacity(0.55 * heavenLight),
                        Color(hex: 0xF0B974).opacity(0.24 * heavenLight),
                        Color.clear
                    ]),
                    startPoint: CGPoint(x: top.x, y: top.y - 6),
                    endPoint: CGPoint(x: top.x, y: top.y + (bottom.y - top.y) * 0.55)
                )
            )
        }
    }

    private func drawRobeFolds(
        in context: inout GraphicsContext,
        pose: PersonPose,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        let length = max(20, pose.hem.y - pose.shoulder.y)
        let folds: [(startX: CGFloat, endX: CGFloat, startT: CGFloat, endT: CGFloat, bend: CGFloat, width: CGFloat)] = [
            (-0.24, -0.46, 0.42, 0.90, -4, 3.0),
            (0.18, 0.36, 0.44, 0.92, 4, 2.6),
            (0.44, 0.58, 0.52, 0.88, 2, 2.2),
            (-0.52, -0.62, 0.50, 0.86, -2, 2.0)
        ]
        let lightAlpha = min(1.0, 0.20 * fireLight + 0.16 * heavenLight)

        for fold in folds {
            let start = CGPoint(
                x: pose.shoulder.x + fold.startX * pose.halfShoulder,
                y: pose.shoulder.y + length * fold.startT
            )
            let end = CGPoint(
                x: pose.hem.x + fold.endX * pose.halfHem,
                y: pose.shoulder.y + length * fold.endT
            )
            let control = CGPoint(
                x: (start.x + end.x) / 2 + fold.bend,
                y: (start.y + end.y) / 2
            )
            var path = Path()
            path.move(to: start)
            path.addQuadCurve(to: end, control: control)
            context.stroke(
                path,
                with: .color(Color.black.opacity(0.22)),
                style: StrokeStyle(lineWidth: fold.width, lineCap: .round)
            )
            if lightAlpha > 0.01 {
                context.stroke(
                    path,
                    with: .color(Color(hex: 0xFFB26A).opacity(Double(lightAlpha))),
                    style: StrokeStyle(lineWidth: fold.width * 0.55, lineCap: .round)
                )
            }
        }
    }

    private func drawRobeRim(
        in context: inout GraphicsContext,
        pose: PersonPose,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        let alpha = 0.40 * max(fireLight, heavenLight)
        guard alpha > 0.01 else {
            return
        }
        let shoulder = CGPoint(x: pose.shoulder.x + pose.halfShoulder - 3, y: pose.shoulder.y + 12)
        let hem = CGPoint(x: pose.hem.x + pose.halfHem - 5, y: pose.hem.y - 20)
        var rim = Path()
        rim.move(to: shoulder)
        rim.addCurve(
            to: hem,
            control1: CGPoint(x: shoulder.x + 7, y: shoulder.y + (pose.hip.y - pose.shoulder.y) * 0.55),
            control2: CGPoint(x: hem.x + 4, y: pose.hem.y - (pose.hem.y - pose.hip.y) * 0.55)
        )
        context.stroke(
            rim,
            with: .color(Color(hex: 0xFFC07A).opacity(Double(alpha))),
            style: StrokeStyle(lineWidth: 2.0, lineCap: .round)
        )
    }

    private func drawCharredHem(
        in context: inout GraphicsContext,
        pose: PersonPose,
        burn: CGFloat,
        time: Double
    ) {
        guard burn > 0.02 else {
            return
        }
        let baseY = pose.hem.y
        let leftX = pose.hem.x - pose.halfHem
        let rightX = pose.hem.x + pose.halfHem
        let pulse = 0.72 + 0.28 * sin(time * 3.1)
        let heat = Double(burn) * pulse

        for index in 0..<5 {
            let t = (CGFloat(index) + 0.5) / 5
            let x = leftX + (rightX - leftX) * t
            let y = baseY + 2 + 2.5 * sin(t * .pi)
            let radius = CGFloat(1.5 + hash01(Double(index) * 2.1 + 0.7) * 2.6)
            context.fill(
                Path(ellipseIn: CGRect(
                    x: x - radius * 4,
                    y: y - radius * 4,
                    width: radius * 8,
                    height: radius * 8
                )),
                with: .color(Color(hex: 0xFF651E).opacity(0.18 * heat))
            )
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(Color(hex: 0xFFC56A).opacity(0.8 * heat))
            )
        }

        for index in 0..<3 {
            let t = (CGFloat(index) + 0.7) / 3.4
            let x = leftX + (rightX - leftX) * t
            let width: CGFloat = 7 + CGFloat(index) * 2
            let height: CGFloat = 9 + CGFloat(hash01(Double(index) * 3.3 + 1.3)) * 9
            var notch = Path()
            notch.move(to: CGPoint(x: x - width / 2, y: baseY + 2))
            notch.addLine(to: CGPoint(x: x + width * 0.1, y: baseY - height))
            notch.addLine(to: CGPoint(x: x + width / 2, y: baseY + 2))
            notch.closeSubpath()
            context.fill(notch, with: .color(Color(hex: 0x070408).opacity(0.92)))
            context.stroke(
                notch,
                with: .color(Color(hex: 0xFF7A24).opacity(0.65 * heat)),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
        }
    }

    private func drawHead(
        in context: inout GraphicsContext,
        center: CGPoint,
        fireLight: CGFloat,
        heavenLight: CGFloat,
        scream: CGFloat
    ) {
        let hairCap = Path(ellipseIn: CGRect(x: center.x - 19, y: center.y - 25, width: 38, height: 42))
        context.fill(hairCap, with: .color(Color(hex: 0x0B080E)))
        if fireLight > 0.01 {
            context.fill(
                hairCap,
                with: .linearGradient(
                    Gradient(colors: [Color.clear, Color(hex: 0x6E3220).opacity(0.45 * fireLight)]),
                    startPoint: CGPoint(x: center.x, y: center.y - 25),
                    endPoint: CGPoint(x: center.x, y: center.y + 17)
                )
            )
        }
        if heavenLight > 0.01 {
            context.fill(
                hairCap,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0xFFE1AC).opacity(0.5 * heavenLight), Color.clear]),
                    startPoint: CGPoint(x: center.x, y: center.y - 25),
                    endPoint: CGPoint(x: center.x, y: center.y - 2)
                )
            )
        }

        let face = Path(ellipseIn: CGRect(x: center.x - 15.5, y: center.y - 18.5, width: 31, height: 39))
        context.fill(
            face,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x130D15), Color(hex: 0x322025), Color(hex: 0x28171B)]),
                startPoint: CGPoint(x: center.x, y: center.y - 19),
                endPoint: CGPoint(x: center.x, y: center.y + 22)
            )
        )
        if fireLight > 0.01 {
            context.fill(
                face,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color(hex: 0x9E4F2C).opacity(0.45 * fireLight),
                        Color(hex: 0xF3A35A).opacity(0.62 * fireLight)
                    ]),
                    startPoint: CGPoint(x: center.x, y: center.y - 16),
                    endPoint: CGPoint(x: center.x, y: center.y + 23)
                )
            )
        }
        if heavenLight > 0.01 {
            context.fill(
                face,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFE5B5).opacity(0.75 * heavenLight),
                        Color(hex: 0xE6AD72).opacity(0.25 * heavenLight),
                        Color.clear
                    ]),
                    startPoint: CGPoint(x: center.x, y: center.y - 22),
                    endPoint: CGPoint(x: center.x, y: center.y + 14)
                )
            )
        }

        if scream > 0.05 {
            let mouthHeight = CGFloat(5.0 + 7.0 * Double(scream))
            let mouthRect = CGRect(x: center.x + 4.0, y: center.y + 10.5, width: 6.5, height: mouthHeight)
            let mouth = Path(ellipseIn: mouthRect)
            context.fill(mouth, with: .color(Color(hex: 0x020104).opacity(0.9 * Double(scream))))
            context.stroke(
                mouth,
                with: .color(Color(hex: 0xFF7E36).opacity(0.35 * Double(scream * fireLight))),
                style: StrokeStyle(lineWidth: 1.2)
            )
        }
    }

    private func drawArm(
        in context: inout GraphicsContext,
        shoulder: CGPoint,
        control: CGPoint,
        hand: CGPoint,
        fireLight: CGFloat,
        heavenLight: CGFloat,
        burn: CGFloat
    ) {
        var path = Path()
        path.move(to: shoulder)
        path.addQuadCurve(to: hand, control: control)

        let width: CGFloat = 20
        context.stroke(
            path,
            with: .color(Color(hex: 0x17111C)),
            style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        )
        if fireLight > 0.01 {
            context.stroke(
                path,
                with: .color(Color(hex: 0xB65426).opacity(0.55 * fireLight)),
                style: StrokeStyle(lineWidth: width * 0.72, lineCap: .round, lineJoin: .round)
            )
        }
        if heavenLight > 0.01 {
            context.stroke(
                path,
                with: .color(Color(hex: 0xFFD9A0).opacity(0.5 * heavenLight)),
                style: StrokeStyle(lineWidth: width * 0.56, lineCap: .round, lineJoin: .round)
            )
        }

        let handRect = CGRect(x: hand.x - 6.5, y: hand.y - 8, width: 13, height: 16)
        let handPath = Path(ellipseIn: handRect)
        context.fill(
            handPath,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x3A1E1C), Color(hex: 0x925234)]),
                startPoint: CGPoint(x: hand.x - 7, y: hand.y - 8),
                endPoint: CGPoint(x: hand.x + 7, y: hand.y + 9)
            )
        )
        if fireLight > 0.01 {
            context.fill(
                handPath,
                with: .linearGradient(
                    Gradient(colors: [Color.clear, Color(hex: 0xFFB060).opacity(0.65 * fireLight)]),
                    startPoint: CGPoint(x: hand.x, y: hand.y - 8),
                    endPoint: CGPoint(x: hand.x, y: hand.y + 9)
                )
            )
        }
        if heavenLight > 0.01 {
            context.fill(
                handPath,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0xFFE0AD).opacity(0.6 * heavenLight), Color.clear]),
                    startPoint: CGPoint(x: hand.x, y: hand.y - 9),
                    endPoint: CGPoint(x: hand.x, y: hand.y + 9)
                )
            )
        }

        if burn > 0.02 {
            let hot = Double(burn) * (0.62 + 0.38 * sin(elapsed * 6.2 + Double(hand.x)))
            let glowRadius: CGFloat = 17
            context.fill(
                Path(ellipseIn: CGRect(
                    x: hand.x - glowRadius,
                    y: hand.y - glowRadius,
                    width: glowRadius * 2,
                    height: glowRadius * 2
                )),
                with: .radialGradient(
                    Gradient(colors: [Color(hex: 0xFF7A22).opacity(0.30 * hot), Color.clear]),
                    center: hand,
                    startRadius: 0,
                    endRadius: glowRadius
                )
            )
            let fingertip = Path(ellipseIn: CGRect(x: hand.x - 5.5, y: hand.y - 5.0, width: 11, height: 11))
            context.fill(fingertip, with: .color(Color(hex: 0x08050A).opacity(0.55 * Double(burn))))
            context.stroke(
                fingertip,
                with: .color(Color(hex: 0xFF8E3A).opacity(0.7 * hot)),
                style: StrokeStyle(lineWidth: 1.2)
            )
        }
    }

    private func drawBurnFissures(
        in context: inout GraphicsContext,
        pose: PersonPose,
        arms: ArmPose,
        burn: CGFloat,
        scream: CGFloat
    ) {
        guard burn > 0.02 else {
            return
        }
        let pulse = 0.7 + 0.3 * sin(elapsed * 5.2)
        let heat = Double(burn) * (0.65 + 0.35 * pulse)
        let s = pose.shoulder
        let hs = pose.halfShoulder

        var crack1 = Path()
        crack1.move(to: CGPoint(x: s.x - hs * 0.55, y: s.y + 26))
        crack1.addLine(to: CGPoint(x: s.x - hs * 0.30, y: s.y + 52))
        crack1.addLine(to: CGPoint(x: s.x - hs * 0.48, y: s.y + 84))
        drawEmberCrack(crack1, heat: heat, in: &context)

        var crack2 = Path()
        crack2.move(to: CGPoint(x: s.x + hs * 0.40, y: s.y + 42))
        crack2.addLine(to: CGPoint(x: s.x + hs * 0.22, y: s.y + 66))
        crack2.addLine(to: CGPoint(x: s.x + hs * 0.38, y: s.y + 96))
        drawEmberCrack(crack2, heat: heat * 0.85, in: &context)

        let upperArm = quadPoint(arms.rightShoulder, arms.rightControl, arms.rightHand, 0.55)
        let wrist = mixPoint(upperArm, arms.rightHand, 0.55)
        var armCrack = Path()
        armCrack.move(to: upperArm)
        armCrack.addLine(to: CGPoint(x: wrist.x - 3, y: wrist.y + 2))
        armCrack.addLine(to: arms.rightHand)
        drawEmberCrack(armCrack, heat: heat, in: &context)

        var neckCrack = Path()
        neckCrack.move(to: CGPoint(x: pose.head.x - 7, y: pose.head.y + 17))
        neckCrack.addLine(to: CGPoint(x: pose.head.x - 4, y: pose.head.y + 29))
        drawEmberCrack(neckCrack, heat: heat * 0.8, in: &context)

        if scream > 0.05 {
            for index in 0..<7 {
                let seed = Double(index) * 2.7 + 1.1
                let phase = fract(elapsed * (0.6 + hash01(seed) * 0.4) + hash01(seed + 2.2))
                let originX = index % 2 == 0 ? pose.head.x - 14 : pose.head.x + 16
                let originY = pose.head.y - 10
                let x = originX + CGFloat((hash01(seed + 3.3) - 0.5) * 46.0 * phase)
                let y = originY - CGFloat(phase) * CGFloat(60 + hash01(seed + 4.4) * 60)
                let alpha = Double(scream) * sin(phase * .pi)
                let radius = CGFloat(1.0 + hash01(seed + 5.5) * 1.4)
                context.fill(
                    Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                    with: .color(Color(hex: 0xFFD07A).opacity(0.85 * alpha))
                )
            }
        }
    }

    private func drawEmberCrack(_ path: Path, heat: Double, in context: inout GraphicsContext) {
        context.stroke(
            path,
            with: .color(Color(hex: 0xFF4B12).opacity(0.22 * heat)),
            style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round)
        )
        context.stroke(
            path,
            with: .color(Color(hex: 0xFF7C22).opacity(0.70 * heat)),
            style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)
        )
        context.stroke(
            path,
            with: .color(Color(hex: 0xFFE29A).opacity(0.92 * heat)),
            style: StrokeStyle(lineWidth: 1.0, lineCap: .round, lineJoin: .round)
        )
    }
}

private struct LaunchParticlesCanvas: View {
    let state: LaunchSceneState

    var body: some View {
        Canvas { context, size in
            let painter = LaunchParticlesPainter(state: state)
            painter.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct LaunchParticlesPainter {
    let state: LaunchSceneState

    private var elapsed: Double {
        state.elapsed
    }

    func draw(in context: inout GraphicsContext, size: CGSize) {
        context.transform = designTransform(for: size)
        drawEmbers(in: &context)
        drawAsh(in: &context)
        drawMotes(in: &context)
    }

    private func drawEmbers(in context: inout GraphicsContext) {
        let fireFactor: Double = state.isYes
            ? max(state.fireIntensity, state.ashAmount * 0.7)
            : 1.0
        guard fireFactor > 0.01 else {
            return
        }

        for index in 0..<44 {
            let seed = Double(index) * 1.618 + 0.37
            let speed = 0.16 + hash01(seed) * 0.18
            let phase = fract(elapsed * speed + hash01(seed + 3.1))
            let fade = sin(phase * .pi)
            let spread = 26 + hash01(seed + 1.7) * 50
            let side: Double = hash01(seed + 2.9) > 0.5 ? 1 : -1
            let startX: CGFloat = 195 + CGFloat(side * spread * 0.95)
            let sway = CGFloat(
                sin(elapsed * 1.4 + seed * 5.0) * 20.0 + (hash01(seed + 4.3) - 0.5) * 70.0 * phase
            )
            let x = startX + sway
            let y = 712 - CGFloat(phase) * CGFloat(450 + hash01(seed + 5.1) * 170)
            let radius = CGFloat(0.7 + hash01(seed + 6.3) * 2.0) * (1.0 - CGFloat(phase) * 0.45)
            let alpha = fade * fireFactor
            guard alpha > 0.01 else {
                continue
            }

            context.fill(
                Path(ellipseIn: CGRect(
                    x: x - radius * 3.2,
                    y: y - radius * 3.2,
                    width: radius * 6.4,
                    height: radius * 6.4
                )),
                with: .color(Color(hex: 0xFF7A22).opacity(0.14 * alpha))
            )

            let hot = phase < 0.45
            let coreColor = hot ? Color(hex: 0xFFEDB8) : Color(hex: 0xFFA23E)
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(coreColor.opacity(min(1.0, alpha * 1.1)))
            )
        }
    }

    private func drawAsh(in context: inout GraphicsContext) {
        guard state.isYes, state.ashAmount > 0.01 else {
            return
        }

        for index in 0..<24 {
            let seed = Double(index) * 2.11 + 0.9
            let speed = 0.07 + hash01(seed) * 0.06
            let phase = fract(elapsed * speed + hash01(seed + 1.0))
            let fade = sin(phase * .pi)
            let baseX = CGFloat(70 + hash01(seed + 2.0) * 250)
            let x = baseX + CGFloat(sin(elapsed * 0.7 + seed) * 18.0)
            let y = 700 - CGFloat(phase) * 430
            let radius = CGFloat(1.0 + hash01(seed + 3.0) * 2.0)
            let alpha = state.ashAmount * fade * (0.55 + 0.45 * hash01(seed + 4.0))
            guard alpha > 0.01 else {
                continue
            }

            context.fill(
                Path(ellipseIn: CGRect(
                    x: x - radius * 4.0,
                    y: y - radius * 4.0,
                    width: radius * 8.0,
                    height: radius * 8.0
                )),
                with: .color(Color(hex: 0xFF8A2A).opacity(0.16 * alpha))
            )

            let coreColor = hash01(seed + 5.0) > 0.45 ? Color(hex: 0xFFB15A) : Color(hex: 0xB97858)
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(coreColor.opacity(min(1.0, alpha * 1.15)))
            )
        }
    }

    private func drawMotes(in context: inout GraphicsContext) {
        guard state.isYes, state.heavenAmount > 0.01 else {
            return
        }

        let intensity = max(state.rayAmount * 0.9, state.heavenAmount * 0.35)

        for index in 0..<36 {
            let seed = Double(index) * 2.71 + 1.3
            let speed = 0.05 + hash01(seed) * 0.05
            let phase = fract(elapsed * speed + hash01(seed + 1.0))
            let fade = sin(phase * .pi)
            let baseX = CGFloat(35 + hash01(seed + 2.0) * 320)
            let x = baseX + CGFloat(sin(elapsed * 0.45 + seed * 3.2) * 16.0)
            let y = 620 - CGFloat(phase) * 480
            let twinkle = 0.55 + 0.45 * sin(elapsed * 2.2 + seed * 8.0)
            let alpha = intensity * fade * twinkle
            guard alpha > 0.01 else {
                continue
            }

            let radius = CGFloat(0.9 + hash01(seed + 3.0) * 2.4)
            context.fill(
                Path(ellipseIn: CGRect(
                    x: x - radius * 5.0,
                    y: y - radius * 5.0,
                    width: radius * 10.0,
                    height: radius * 10.0
                )),
                with: .color(Color(hex: 0xFFE2A0).opacity(0.12 * alpha))
            )
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(Color(hex: 0xFFF3D2).opacity(min(1.0, alpha)))
            )
        }
    }
}

private func designTransform(for size: CGSize) -> CGAffineTransform {
    let scale = min(size.width / 390, size.height / 780)
    let originX = (size.width - 390 * scale) / 2
    let originY = (size.height - 780 * scale) / 2
    return CGAffineTransform(translationX: originX, y: originY)
        .scaledBy(x: scale, y: scale)
}

private func dampedHairPoint(_ point: CGPoint, lagged: CGPoint, weight: CGFloat, limit: CGFloat) -> CGPoint {
    let dx = max(-limit, min(limit, (lagged.x - point.x) * weight))
    let dy = max(-limit, min(limit, (lagged.y - point.y) * weight))
    return CGPoint(x: point.x + dx, y: point.y + dy)
}

private func hairRibbonPath(
    root: CGPoint,
    c1: CGPoint,
    c2: CGPoint,
    end: CGPoint,
    rootWidth: CGFloat,
    midWidth: CGFloat,
    endWidth: CGFloat
) -> Path {
    let steps = 24
    var centers: [CGPoint] = []
    var widths: [CGFloat] = []
    centers.reserveCapacity(steps + 1)
    widths.reserveCapacity(steps + 1)

    for step in 0...steps {
        let t = CGFloat(step) / CGFloat(steps)
        let mt = 1 - t
        let x = mt * mt * mt * root.x + 3 * mt * mt * t * c1.x + 3 * mt * t * t * c2.x + t * t * t * end.x
        let y = mt * mt * mt * root.y + 3 * mt * mt * t * c1.y + 3 * mt * t * t * c2.y + t * t * t * end.y
        centers.append(CGPoint(x: x, y: y))
        let averageEnds = (rootWidth + endWidth) * 0.5
        let bulge = (midWidth - averageEnds) * sin(t * .pi)
        widths.append(max(2, rootWidth + (endWidth - rootWidth) * t + bulge))
    }

    var left: [CGPoint] = []
    var right: [CGPoint] = []
    left.reserveCapacity(steps + 1)
    right.reserveCapacity(steps + 1)

    for index in 0...steps {
        let previous = centers[max(0, index - 1)]
        let next = centers[min(steps, index + 1)]
        let dx = next.x - previous.x
        let dy = next.y - previous.y
        let length = max(0.001, sqrt(dx * dx + dy * dy))
        let nx = -dy / length
        let ny = dx / length
        let half = widths[index] * 0.5
        left.append(CGPoint(x: centers[index].x + nx * half, y: centers[index].y + ny * half))
        right.append(CGPoint(x: centers[index].x - nx * half, y: centers[index].y - ny * half))
    }

    var path = Path()
    path.move(to: left[0])
    for index in 1...steps {
        path.addLine(to: left[index])
    }

    let tipCenter = centers[steps]
    let previousCenter = centers[steps - 1]
    let tipDx = tipCenter.x - previousCenter.x
    let tipDy = tipCenter.y - previousCenter.y
    let tipLength = max(0.001, sqrt(tipDx * tipDx + tipDy * tipDy))
    let tipControl = CGPoint(
        x: tipCenter.x + tipDx / tipLength * widths[steps] * 0.45,
        y: tipCenter.y + tipDy / tipLength * widths[steps] * 0.45
    )
    path.addQuadCurve(to: right[steps], control: tipControl)
    for index in stride(from: steps - 1, through: 0, by: -1) {
        path.addLine(to: right[index])
    }
    path.closeSubpath()
    return path
}

private func flamePath(
    cx: CGFloat,
    baseY: CGFloat,
    width: CGFloat,
    height: CGFloat,
    time: Double,
    seed: Double
) -> Path {
    let sway = valueNoise(time * 1.35 + seed)
    let curl = valueNoise(time * 2.05 + seed * 1.7 + 8.1)
    let tipX = cx + CGFloat((sway - 0.5) * 0.9 + (curl - 0.5) * 0.35) * width
    let curlOffset = CGFloat(curl - 0.5) * width * 0.55

    var path = Path()
    path.move(to: CGPoint(x: tipX, y: baseY - height))
    path.addCurve(
        to: CGPoint(x: cx + width * 0.5, y: baseY - height * 0.28),
        control1: CGPoint(x: cx + width * 0.16 + tipX * 0.22, y: baseY - height * 0.78),
        control2: CGPoint(x: cx + width * 0.52 + curlOffset * 0.35, y: baseY - height * 0.56)
    )
    path.addQuadCurve(
        to: CGPoint(x: cx - width * 0.05, y: baseY),
        control: CGPoint(x: cx + width * 0.50, y: baseY - height * 0.05)
    )
    path.addQuadCurve(
        to: CGPoint(x: cx - width * 0.5, y: baseY - height * 0.28),
        control: CGPoint(x: cx - width * 0.48, y: baseY - height * 0.05)
    )
    path.addCurve(
        to: CGPoint(x: tipX, y: baseY - height),
        control1: CGPoint(x: cx - width * 0.50 + curlOffset * 0.35, y: baseY - height * 0.56),
        control2: CGPoint(x: cx - width * 0.16 + tipX * 0.22, y: baseY - height * 0.78)
    )
    path.closeSubpath()
    return path
}

private func mixPoint(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
}

private func quadPoint(_ a: CGPoint, _ control: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    let mt = 1 - t
    return CGPoint(
        x: mt * mt * a.x + 2 * mt * t * control.x + t * t * b.x,
        y: mt * mt * a.y + 2 * mt * t * control.y + t * t * b.y
    )
}

private func fract(_ value: Double) -> Double {
    value - floor(value)
}

private func hash01(_ value: Double) -> Double {
    let raw = sin(value * 127.1 + 311.7) * 43758.5453123
    return raw - floor(raw)
}

private func valueNoise(_ x: Double) -> Double {
    let i = floor(x)
    let f = x - i
    let u = f * f * (3.0 - 2.0 * f)
    return hash01(i) * (1.0 - u) + hash01(i + 1.0) * u
}

private func rockNoise(_ x: Double) -> Double {
    let v = sin(x * 1.73 + 0.5) * 0.5 + sin(x * 0.61 + 2.1) * 0.3 + sin(x * 3.17 + 4.4) * 0.2
    return 0.5 + 0.5 * v
}

private func smoothstep(_ edge0: Double, _ edge1: Double, _ value: Double) -> Double {
    let t = min(max((value - edge0) / (edge1 - edge0), 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)
}
