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
            return 0.16 * smoothstep(0.0, 1.6, elapsed)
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

    var uprightAmount: Double {
        guard isYes else {
            return 0
        }
        return smoothstep(2.6, 4.5, elapsed)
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

    var cowerAmount: Double {
        if !isYes {
            return 0.86
        }
        return 1.0 - uprightAmount * 0.92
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
        return smoothstep(0.6, 1.15, elapsed)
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
            let painter = LaunchHellBackdropPainter(elapsed: state.elapsed)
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
        drawLavaCracks(in: &context, width: width, height: height)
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

        let glowCenter = CGPoint(x: width * 0.47, y: height * 0.16)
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

        let origin = CGPoint(x: width * 0.46, y: -height * 0.08)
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
                Path(ellipseIn: CGRect(x: 35, y: 500, width: 320, height: 170)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(hex: 0xFF7A24).opacity(0.5 * fireLight),
                        Color(hex: 0xD43A12).opacity(0.22 * fireLight),
                        Color.clear
                    ]),
                    center: CGPoint(x: 195, y: 585),
                    startRadius: 0,
                    endRadius: 165
                )
            )
        }

        if heavenLight > 0.01 {
            context.fill(
                Path(ellipseIn: CGRect(x: 20, y: 420, width: 350, height: 240)),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(hex: 0xFFE2A6).opacity(0.34 * heavenLight),
                        Color(hex: 0xF7B86A).opacity(0.12 * heavenLight),
                        Color.clear
                    ]),
                    center: CGPoint(x: 195, y: 560),
                    startRadius: 0,
                    endRadius: 180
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
            let xBase: CGFloat = CGFloat(105 + hash01(seed + 1.0) * 180)
            let x = xBase + CGFloat(sin(elapsed * 0.55 + seed) * 22.0 + (valueNoise(elapsed * 0.35 + seed) - 0.5) * 46.0)
            let y = 560 - CGFloat(phase) * 380
            let puffWidth = CGFloat(120 + hash01(seed + 2.0) * 120)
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
                (118, 650, 64, 88, 1.4),
                (154, 662, 56, 78, 3.1),
                (195, 666, 68, 100, 5.2),
                (236, 660, 54, 76, 7.4),
                (274, 648, 62, 86, 9.3)
            ]
            : [
                (70, 632, 104, 236, 0.8),
                (112, 640, 86, 180, 2.6),
                (150, 646, 76, 132, 4.4),
                (240, 646, 76, 136, 6.2),
                (278, 640, 86, 184, 8.1),
                (320, 632, 102, 230, 10.4)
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

private struct LaunchPersonPainter {
    let state: LaunchSceneState

    private var elapsed: Double {
        state.elapsed
    }

    func draw(in context: inout GraphicsContext, size: CGSize) {
        context.transform = designTransform(for: size)

        let cower = CGFloat(state.cowerAmount)
        let lookUp = CGFloat(state.lookUpAmount)
        let wipe = CGFloat(state.wipeAmount)
        let fireLight = CGFloat(state.fireLight)
        let heavenLight = CGFloat(state.heavenLight)
        let breath = CGFloat(sin(elapsed * 1.45))
        let tremble = CGFloat(sin(elapsed * 6.8)) * cower * 0.6

        let cx: CGFloat = 195
        let floorY: CGFloat = 611
        let leanX = -5 * cower + tremble
        let hunch = 13 * cower
        let shoulderY: CGFloat = 354 + hunch * 0.85 - breath
        let headX = cx + leanX - lookUp * 1.5
        let headY: CGFloat = 312 + hunch - breath * 0.6 - lookUp * 6
        let halfShoulder: CGFloat = 44 - cower * 5
        let halfHem: CGFloat = 55
        let topShoulderY = shoulderY - 7

        context.fill(
            Path(ellipseIn: CGRect(x: cx - 88, y: floorY - 9, width: 176, height: 28)),
            with: .radialGradient(
                Gradient(colors: [Color.black.opacity(0.62), Color.black.opacity(0)]),
                center: CGPoint(x: cx, y: floorY + 4),
                startRadius: 0,
                endRadius: 88
            )
        )

        let neckRect = CGRect(
            x: headX - 8.5,
            y: headY + 14,
            width: 17,
            height: max(12, shoulderY - headY - 4)
        )
        let neck = Path(roundedRect: neckRect, cornerRadius: 8.5, style: .continuous)
        context.fill(
            neck,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x130E16), Color(hex: 0x2D1B20)]),
                startPoint: CGPoint(x: headX, y: headY + 14),
                endPoint: CGPoint(x: headX, y: shoulderY + 8)
            )
        )
        if fireLight > 0.01 {
            context.fill(
                neck,
                with: .linearGradient(
                    Gradient(colors: [Color.clear, Color(hex: 0xA34D29).opacity(0.7 * fireLight)]),
                    startPoint: CGPoint(x: headX, y: headY + 14),
                    endPoint: CGPoint(x: headX, y: shoulderY + 8)
                )
            )
        }
        if heavenLight > 0.01 {
            context.fill(
                neck,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0xFFE4B2).opacity(0.55 * heavenLight), Color.clear]),
                    startPoint: CGPoint(x: headX, y: headY + 10),
                    endPoint: CGPoint(x: headX, y: shoulderY + 8)
                )
            )
        }

        var robe = Path()
        robe.move(to: CGPoint(x: cx - halfShoulder, y: shoulderY))
        robe.addCurve(
            to: CGPoint(x: cx, y: topShoulderY),
            control1: CGPoint(x: cx - halfShoulder * 0.72, y: shoulderY - 5),
            control2: CGPoint(x: cx - halfShoulder * 0.30, y: topShoulderY - 1)
        )
        robe.addCurve(
            to: CGPoint(x: cx + halfShoulder, y: shoulderY),
            control1: CGPoint(x: cx + halfShoulder * 0.30, y: topShoulderY - 1),
            control2: CGPoint(x: cx + halfShoulder * 0.72, y: shoulderY - 5)
        )
        robe.addCurve(
            to: CGPoint(x: cx + halfHem, y: floorY - 4),
            control1: CGPoint(x: cx + halfShoulder + 5, y: shoulderY + 78),
            control2: CGPoint(x: cx + halfHem + 6, y: floorY - 132)
        )
        robe.addQuadCurve(
            to: CGPoint(x: cx - halfHem, y: floorY - 4),
            control: CGPoint(x: cx - 2, y: floorY + 7)
        )
        robe.addCurve(
            to: CGPoint(x: cx - halfShoulder, y: shoulderY),
            control1: CGPoint(x: cx - halfHem - 6, y: floorY - 132),
            control2: CGPoint(x: cx - halfShoulder - 5, y: shoulderY + 78)
        )
        robe.closeSubpath()

        context.fill(
            robe,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x14101A), Color(hex: 0x1D1620), Color(hex: 0x2A1B21)]),
                startPoint: CGPoint(x: cx, y: topShoulderY),
                endPoint: CGPoint(x: cx, y: floorY)
            )
        )

        if fireLight > 0.01 {
            context.fill(
                robe,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color(hex: 0x7A2E18).opacity(0.35 * fireLight),
                        Color(hex: 0xD96524).opacity(0.8 * fireLight),
                        Color(hex: 0xFFC15C).opacity(0.9 * fireLight)
                    ]),
                    startPoint: CGPoint(x: cx, y: topShoulderY + 20),
                    endPoint: CGPoint(x: cx, y: floorY)
                )
            )
            context.fill(
                robe,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.clear,
                        Color.clear,
                        Color(hex: 0xFF8C3A).opacity(0.32 * fireLight)
                    ]),
                    startPoint: CGPoint(x: cx - halfHem, y: floorY - 120),
                    endPoint: CGPoint(x: cx + halfHem, y: floorY - 20)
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
                    startPoint: CGPoint(x: cx, y: topShoulderY - 6),
                    endPoint: CGPoint(x: cx, y: floorY - 150)
                )
            )
        }

        drawRobeFolds(in: &context, cx: cx, shoulderY: shoulderY, fireLight: fireLight, heavenLight: heavenLight)

        var rim = Path()
        rim.move(to: CGPoint(x: cx + halfShoulder - 2, y: shoulderY + 12))
        rim.addCurve(
            to: CGPoint(x: cx + halfHem - 5, y: floorY - 28),
            control1: CGPoint(x: cx + halfShoulder + 5, y: shoulderY + 86),
            control2: CGPoint(x: cx + halfHem, y: floorY - 136)
        )
        let rimAlpha = 0.34 * max(fireLight, heavenLight)
        if rimAlpha > 0.01 {
            context.stroke(
                rim,
                with: .color(Color(hex: 0xFFC07A).opacity(Double(rimAlpha))),
                style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
            )
        }

        let leftShoulder = CGPoint(x: cx - halfShoulder + 3, y: shoulderY + 16)
        let leftRestElbow = CGPoint(x: cx - halfShoulder - 9, y: shoulderY + 82)
        let leftCowerElbow = CGPoint(x: cx - halfShoulder - 3, y: shoulderY + 54)
        let leftRestHand = CGPoint(x: cx - halfShoulder - 3, y: shoulderY + 150)
        let leftCowerHand = CGPoint(x: cx - 20, y: shoulderY + 84)
        let leftElbow = mixPoint(leftRestElbow, leftCowerElbow, cower)
        let leftHand = mixPoint(leftRestHand, leftCowerHand, cower)
        drawArm(
            in: &context,
            shoulder: leftShoulder,
            control: leftElbow,
            hand: leftHand,
            fireLight: fireLight,
            heavenLight: heavenLight
        )

        drawHead(
            in: &context,
            center: CGPoint(x: headX, y: headY),
            fireLight: fireLight,
            heavenLight: heavenLight
        )

        let rightShoulder = CGPoint(x: cx + halfShoulder - 3, y: shoulderY + 16)
        let rightRestElbow = CGPoint(x: cx + halfShoulder + 9, y: shoulderY + 82)
        let rightCowerElbow = CGPoint(x: cx + halfShoulder + 3, y: shoulderY + 56)
        let rightRestHand = CGPoint(x: cx + halfShoulder + 3, y: shoulderY + 150)
        let rightCowerHand = CGPoint(x: cx + 21, y: shoulderY + 86)
        let baseRightElbow = mixPoint(rightRestElbow, rightCowerElbow, cower)
        let baseRightHand = mixPoint(rightRestHand, rightCowerHand, cower)
        let wipeHand = CGPoint(
            x: headX + 12.5 + CGFloat(sin(elapsed * 11.5)) * 3.2,
            y: headY - 4 + CGFloat(sin(elapsed * 9.0)) * 1.6
        )
        let wipeElbow = CGPoint(x: cx + halfShoulder + 16, y: shoulderY - 10)
        let rightElbow = mixPoint(baseRightElbow, wipeElbow, wipe)
        let rightHand = mixPoint(baseRightHand, wipeHand, wipe)
        drawArm(
            in: &context,
            shoulder: rightShoulder,
            control: rightElbow,
            hand: rightHand,
            fireLight: fireLight,
            heavenLight: heavenLight
        )
    }

    private func drawRobeFolds(
        in context: inout GraphicsContext,
        cx: CGFloat,
        shoulderY: CGFloat,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        let folds: [(startX: CGFloat, startY: CGFloat, endX: CGFloat, endY: CGFloat, bend: CGFloat, width: CGFloat)] = [
            (-14, 92, -27, 186, -10, 3.2),
            (10, 96, 22, 190, 9, 2.8),
            (30, 118, 36, 178, 5, 2.2),
            (-34, 116, -40, 174, -5, 2.0)
        ]
        let lightAlpha = min(1.0, 0.20 * fireLight + 0.16 * heavenLight)

        for fold in folds {
            let start = CGPoint(x: cx + fold.startX, y: shoulderY + fold.startY)
            let end = CGPoint(x: cx + fold.endX, y: shoulderY + fold.endY)
            let control = CGPoint(x: (start.x + end.x) / 2 + fold.bend, y: (start.y + end.y) / 2)
            var path = Path()
            path.move(to: start)
            path.addQuadCurve(to: end, control: control)
            context.stroke(
                path,
                with: .color(Color.black.opacity(0.24)),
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

    private func drawHead(
        in context: inout GraphicsContext,
        center: CGPoint,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        let hairRect = CGRect(x: center.x - 20, y: center.y - 25, width: 40, height: 44)
        let hair = Path(ellipseIn: hairRect)
        context.fill(hair, with: .color(Color(hex: 0x0B080E)))
        if fireLight > 0.01 {
            context.fill(
                hair,
                with: .linearGradient(
                    Gradient(colors: [Color.clear, Color(hex: 0x6E3220).opacity(0.45 * fireLight)]),
                    startPoint: CGPoint(x: center.x, y: center.y - 25),
                    endPoint: CGPoint(x: center.x, y: center.y + 19)
                )
            )
        }
        if heavenLight > 0.01 {
            context.fill(
                hair,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0xFFE1AC).opacity(0.5 * heavenLight), Color.clear]),
                    startPoint: CGPoint(x: center.x, y: center.y - 25),
                    endPoint: CGPoint(x: center.x, y: center.y - 2)
                )
            )
        }

        let faceRect = CGRect(x: center.x - 16.5, y: center.y - 18.5, width: 33, height: 41)
        let face = Path(ellipseIn: faceRect)
        context.fill(
            face,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x140E16), Color(hex: 0x342025), Color(hex: 0x2A181C)]),
                startPoint: CGPoint(x: center.x, y: center.y - 19),
                endPoint: CGPoint(x: center.x, y: center.y + 23)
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
                    endPoint: CGPoint(x: center.x, y: center.y + 24)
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
                    startPoint: CGPoint(x: center.x, y: center.y - 23),
                    endPoint: CGPoint(x: center.x, y: center.y + 14)
                )
            )
        }
    }

    private func drawArm(
        in context: inout GraphicsContext,
        shoulder: CGPoint,
        control: CGPoint,
        hand: CGPoint,
        fireLight: CGFloat,
        heavenLight: CGFloat
    ) {
        var path = Path()
        path.move(to: shoulder)
        path.addQuadCurve(to: hand, control: control)

        let width: CGFloat = 21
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

        let handRect = CGRect(x: hand.x - 7, y: hand.y - 8.5, width: 14, height: 17)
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
            let startX: CGFloat = 195 + CGFloat(side * spread * 0.45)
            let sway = CGFloat(
                sin(elapsed * 1.4 + seed * 5.0) * 20.0 + (hash01(seed + 4.3) - 0.5) * 70.0 * phase
            )
            let x = startX + sway
            let y = 608 - CGFloat(phase) * CGFloat(430 + hash01(seed + 5.1) * 160)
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
            let y = 590 - CGFloat(phase) * 420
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
