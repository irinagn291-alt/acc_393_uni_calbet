import SwiftUI

struct LabOnboarding: View {
    let finish: (Bool) -> Void

    @EnvironmentObject private var academy: qH8z1_27
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var direction
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var page = 0
    @State private var position = 0.0

    private var flow: Double { direction == .rightToLeft ? -1 : 1 }

    private var motionIsReduced: Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-forceReducedMotionQA") { return true }
        #endif
        return reduceMotion
    }

    var body: some View {
        GeometryReader { proxy in
            let height = min(530, max(210, proxy.size.height * 0.56))
            let artworkHeight = typeSize.isAccessibilitySize ? min(height, 370) : height
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text(verbatim: uniCalbetDisplayName).font(.caption.monospaced().weight(.heavy)).tracking(3)
                        Spacer()
                        Button(academy.lab("onboardSkip")) { finish(false) }
                            .frame(minHeight: 44).accessibilityIdentifier("onboard-skip")
                    }
                    GeometryReader { stage in
                        let field = LabMorphArtwork.field(in: stage.size)
                        ZStack(alignment: .topLeading) {
                            LabMorphArtwork(progress: position)
                                .contentShape(Rectangle())
                                .gesture(drag(width: proxy.size.width))
                                .accessibilityHidden(true)
                            if page == 2 && abs(position - 2) < 0.02 {
                                ZStack {
                                    Button {
                                        finish(true)
                                    } label: {
                                        Text("B3").font(.caption.monospaced().weight(.heavy)).foregroundStyle(.white)
                                            .frame(width: 35, height: 35).background(labRed, in: Circle())
                                            .padding(3).overlay { Circle().strokeBorder(labRed, lineWidth: 1) }
                                            .frame(width: 48, height: 48)
                                            .contentShape(Rectangle())
                                    }.buttonStyle(.plain)
                                        .accessibilityLabel(academy.lab("onboardOpen"))
                                        .accessibilityIdentifier("onboard-open-marker")
                                }.frame(width: 48, height: 48)
                                    .position(x: field.minX + field.width * 0.94,
                                              y: field.minY + field.height * 0.58)
                            }
                        }.environment(\.layoutDirection, .leftToRight)
                    }.frame(height: artworkHeight)
                    VStack(alignment: .leading, spacing: 7) {
                        Text(academy.lab("onboardTitle\(page)"))
                            .font(.system(.largeTitle, design: .serif).weight(.black))
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("onboard-title-\(page)")
                        Text(academy.lab("onboardBody\(page)"))
                            .font(.subheadline).foregroundStyle(labMuted)
                    }
                    HStack(alignment: .center, spacing: 12) {
                        HStack(spacing: 0) {
                            ForEach(0..<3) { index in
                                Button { settle(index) } label: {
                                    Capsule().fill(index == page ? labRed : labLine)
                                        .frame(width: index == page ? 23 : 8, height: 5)
                                        .frame(width: 39, height: 44).contentShape(Rectangle())
                                }.buttonStyle(.plain)
                                    .accessibilityLabel(academy.lab("onboardPage", (index + 1).formatted(.number.locale(academy.labLocale))))
                                    .accessibilityAddTraits(index == page ? .isSelected : [])
                                    .accessibilityIdentifier("onboard-page-\(index)")
                            }
                        }
                        Spacer(minLength: 0)
                        Button {
                            if page == 2 { finish(true) } else { settle(page + 1) }
                        } label: {
                            Label(academy.lab(page == 2 ? "onboardOpen" : "onboardNext"), systemImage: "arrow.forward")
                                .labAction()
                        }.buttonStyle(.plain).accessibilityIdentifier("onboard-next")
                    }
                }.padding(.horizontal, 22).padding(.bottom, 25)
                    .frame(maxWidth: 920, alignment: .leading).frame(maxWidth: .infinity)
            }.scrollBounceBehavior(.basedOnSize)
        }.labPaperPage().preferredColorScheme(.light)
    }

    private func drag(width: Double) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { gesture in
                guard !motionIsReduced, abs(gesture.translation.width) > abs(gesture.translation.height) else { return }
                let delta = -gesture.translation.width * flow / max(200, width * 0.58)
                position = min(2, max(0, Double(page) + delta))
            }
            .onEnded { gesture in
                guard abs(gesture.translation.width) > abs(gesture.translation.height) else {
                    settle(page)
                    return
                }
                let distance = -gesture.translation.width * flow
                let threshold = max(45, width * 0.13)
                settle(abs(distance) < threshold ? page : page + (distance > 0 ? 1 : -1))
            }
    }

    private func settle(_ next: Int) {
        let next = min(2, max(0, next))
        page = next
        if motionIsReduced {
            position = Double(next)
        } else {
            withAnimation(.easeOut(duration: 0.32)) { position = Double(next) }
        }
    }
}

private struct LabMorphArtwork: View, Animatable {
    var progress: Double
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private var phase: Double { min(2, max(0, progress)) }
    private var spread: Double { min(1, phase) }
    private var assemble: Double { max(0, phase - 1) }

    var body: some View {
        Canvas { context, size in
            let bounds = CGRect(origin: .zero, size: size)
            let field = Self.field(in: size)
            let background = colour((0.99, 0.83, 0.57), (0.95, 0.69, 0.46), (0.78, 0.88, 0.75))
            let hero = colour((0.76, 0.19, 0.11), (0.75, 0.23, 0.18), (0.91, 0.94, 0.85))
            context.fill(Path(bounds), with: .color(background))
            drawGuide(in: context, bounds: bounds)

            let contour = outline(field: field)
            context.fill(contour, with: .color(hero))
            context.stroke(contour, with: .color(labInk.opacity(0.55)), lineWidth: 1)
            context.drawLayer { layer in
                layer.clip(to: contour)
                drawRings(in: layer, field: field, ink: .white.opacity(0.55 * (1 - assemble)))
                layer.stroke(LabPitch.lines(in: field.insetBy(dx: 4, dy: 4)),
                             with: .color(labInk.opacity(assemble * 0.8)), lineWidth: 1.4)
                drawEvents(in: layer, field: field)
            }
        }.overlay { Rectangle().strokeBorder(labInk.opacity(0.18)) }
    }

    static func field(in size: CGSize) -> CGRect {
        let maxWidth = size.width * 0.76
        let height = min(size.height * 0.72, maxWidth / 1.55)
        let width = height * 1.55
        return CGRect(x: (size.width - width) / 2, y: (size.height - height) / 2, width: width, height: height)
    }

    private func outline(field: CGRect) -> Path {
        let formation = 2 + assemble * 10
        let radiusX = 12 + field.width * (0.33 * spread + 0.17 * assemble) - 12 * assemble
        let radiusY = 12 + field.height * (0.49 * spread + 0.01 * assemble) - 12 * assemble
        let center = CGPoint(x: field.midX - field.width * 0.19 * (1 - spread),
                             y: field.midY + field.height * 0.14 * (1 - spread))
        var outline = Path()
        for index in 0..<120 {
            let angle = Double(index) * 2 * .pi / 120
            let wave = 1 + sin(angle * 3 + spread * 0.8) * 0.12 * spread * (1 - assemble)
                + cos(angle * 5) * 0.075 * spread * (1 - assemble)
            let x = cos(angle), y = sin(angle)
            let point = CGPoint(x: center.x + (x < 0 ? -1 : 1) * pow(abs(x), 2 / formation) * radiusX * wave,
                                y: center.y + (y < 0 ? -1 : 1) * pow(abs(y), 2 / formation) * radiusY * wave)
            if index == 0 { outline.move(to: point) } else { outline.addLine(to: point) }
        }
        outline.closeSubpath()
        return outline
    }

    private func drawGuide(in context: GraphicsContext, bounds: CGRect) {
        let gap = max(14, min(bounds.width, bounds.height) / 18)
        var grid = Path()
        for x in stride(from: gap, to: bounds.width, by: gap) {
            for y in stride(from: gap, to: bounds.height, by: gap) {
                grid.addEllipse(in: CGRect(x: x, y: y, width: 1.4, height: 1.4))
            }
        }
        context.fill(grid, with: .color(labInk.opacity(0.24)))
        var marks = Path()
        for x in [bounds.width * 0.08, bounds.width * 0.92] {
            for y in [bounds.height * 0.1, bounds.height * 0.90] {
                marks.move(to: CGPoint(x: x - 5, y: y))
                marks.addLine(to: CGPoint(x: x + 5, y: y))
                marks.move(to: CGPoint(x: x, y: y - 5))
                marks.addLine(to: CGPoint(x: x, y: y + 5))
            }
        }
        context.stroke(marks, with: .color(labInk.opacity(0.60)), lineWidth: 1)
    }

    private func drawRings(in context: GraphicsContext, field: CGRect, ink: Color) {
        for ring in 1...4 {
            let width = field.width * Double(ring) * 0.13 * spread
            let height = width * (0.93 + 0.38 * assemble)
            let x = field.midX - field.width * 0.10 * (1 - assemble)
            let y = field.midY - field.height * 0.06
            let ringPath = Path(ellipseIn: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
            context.stroke(ringPath, with: .color(ink), style: StrokeStyle(lineWidth: 1.2, dash: ring.isMultiple(of: 2) ? [2, 4] : []))
        }
    }

    private func drawEvents(in context: GraphicsContext, field: CGRect) {
        for shot in LabMatch.bank.first?.shots ?? [] {
            let x = field.minX + Double(shot.x) * field.width / 100
            let y = field.minY + Double(shot.y) * field.height / 100
            let center = CGPoint(x: field.midX + (x - field.midX) * assemble,
                                 y: field.midY + (y - field.midY) * assemble)
            let cloud = (1 - assemble) * 14 + (2 + Double(shot.chance) * 0.11) * assemble
            let rect = CGRect(x: center.x - cloud, y: center.y - cloud, width: cloud * 2, height: cloud * 2)
            let mark = Path(ellipseIn: rect)
            let openingOpacity = shot.id == "B3" && assemble > 0.977 ? 0.0 : 1.0
            context.fill(mark, with: .color(labSideInk(shot.side).opacity(assemble * 0.86 * openingOpacity)))
        }
    }

    private func colour(_ first: (Double, Double, Double), _ second: (Double, Double, Double),
                        _ third: (Double, Double, Double)) -> Color {
        func interpolate(_ a: Double, _ b: Double, _ c: Double) -> Double {
            a + (b - a) * spread + (c - b) * assemble
        }
        return Color(red: interpolate(first.0, second.0, third.0), green: interpolate(first.1, second.1, third.1),
                     blue: interpolate(first.2, second.2, third.2))
    }
}
