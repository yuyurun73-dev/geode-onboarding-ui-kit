import SwiftUI

/// 画面に入った時、下から浮かびながらぼけが取れて現れる
struct Rise: ViewModifier {
    let delay: Double
    @State private var on = false
    func body(content: Content) -> some View {
        content.opacity(on ? 1 : 0).offset(y: on ? 0 : 18).blur(radius: on ? 0 : 6)
            .onAppear { withAnimation(.spring(response: 0.55, dampingFraction: 0.86).delay(delay)) { on = true } }
    }
}

/// 押すと少し沈むボタン
struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.96 : 1).animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// .rise(0.08) のように、遅らせて順に出す
extension View {
    func rise(_ delay: Double = 0) -> some View { modifier(Rise(delay: delay)) }
}

/// 上の辺がゆれる液体の形
struct WavyTop: Shape {
    var top: CGFloat; var amp: CGFloat = 5; var phase: CGFloat = 0
    var animatableData: AnimatablePair<CGFloat, CGFloat> { get { AnimatablePair(top, phase) } set { top = newValue.first; phase = newValue.second } }
    func path(in r: CGRect) -> Path {
        var p = Path(); p.move(to: CGPoint(x: r.minX, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: top))
        for i in 0...24 { let x = r.minX + r.width * CGFloat(i) / 24; p.addLine(to: CGPoint(x: x, y: top + sin(CGFloat(i) / 24 * .pi * 4 + phase) * amp)) }
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); p.closeSubpath(); return p
    }
}

/// 波が下から画面を覆い、上へ抜ける切り替え。onCovered で中身を入れ替える
struct WaveRun: View {
    let onCovered: () -> Void; let onDone: () -> Void
    @State private var y: CGFloat = 900
    @State private var phase: CGFloat = 0
    var body: some View {
        ZStack(alignment: .top) {
            WavyTop(top: 22, amp: 9, phase: phase + 1.4).fill(OB.acc.opacity(0.35)).frame(width: 402, height: 1000).offset(y: -18)
            WavyTop(top: 22, amp: 11, phase: phase).fill(OB.acc).frame(width: 402, height: 1000)
        }
        .frame(width: 402, height: 1000, alignment: .top)
        .offset(y: y)
        .frame(width: 402, height: 874, alignment: .top)
        .allowsHitTesting(false)
        .task {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { phase = .pi * 2 }
            try? await Task.sleep(for: .milliseconds(16))
            Haptic.tap()
            withAnimation(.timingCurve(0.62, 0, 0.38, 1, duration: 0.5)) { y = -60 }
            try? await Task.sleep(for: .milliseconds(520))
            onCovered()
            try? await Task.sleep(for: .milliseconds(90))
            withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 0.6)) { y = -1080 }
            try? await Task.sleep(for: .milliseconds(620))
            onDone()
        }
    }
}

/// 泡がはじける
struct BubbleBurst: View {
    var area: CGRect; var color: Color = .white; var count = 7
    @State private var go = false
    @State private var seeds: [(CGFloat, CGFloat, CGFloat)] = []
    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(seeds.indices, id: \.self) { i in
                let s = seeds[i]
                Circle().fill(color).frame(width: s.2 * 2, height: s.2 * 2).scaleEffect(go ? 1.6 : 0.2).opacity(go ? 0 : 1).offset(x: s.0 - s.2, y: s.1 - s.2)
            }
        }.allowsHitTesting(false)
        .onAppear {
            seeds = (0..<count).map { _ in (CGFloat.random(in: area.minX...area.maxX), CGFloat.random(in: area.minY...area.maxY), CGFloat.random(in: 5...12)) }
            withAnimation(.easeOut(duration: 0.45)) { go = true }
        }
    }
}

/// 数字が約1.4秒で目標まで増える
struct CountUp: View {
    let to: Int; var font: Font = .system(size: 44, weight: .heavy, design: .rounded); var color: Color = OB.acc
    @State private var v = 0
    @State private var pops = 0
    var body: some View {
        OText("\(v)").font(font).foregroundStyle(color).monospacedDigit().contentTransition(.numericText(value: Double(v)))
            .task(id: to) {
                v = 0
                let n = 28
                for i in 1...n {
                    try? await Task.sleep(for: .milliseconds(50))
                    let t = Double(i) / Double(n); let e = 1 - pow(1 - t, 3)
                    withAnimation(.snappy(duration: 0.12)) { v = Int(Double(to) * e) }
                    if i % 7 == 0 { pops += 1; Haptic.tap() }
                }
            }
    }
}

/// 紙吹雪
struct Confetti: View {
    struct P { let x: CGFloat; let delay: Double; let size: CGFloat; let color: Color; let spin: Double; let drift: CGFloat }
    @State private var start = Date()
    let ps: [P] = (0..<46).map { _ in P(x: .random(in: 0...402), delay: .random(in: 0...0.35), size: .random(in: 6...11), color: [OB.acc, OB.c(0x8F7FEE), OB.c(0xFFC84A), OB.c(0xFF7AA8), OB.c(0x2DC75C)].randomElement()!, spin: .random(in: -540...540), drift: .random(in: -40...40)) }
    var body: some View {
        TimelineView(.animation) { tl in
            SwiftUI.Canvas { ctx, _ in draw(ctx, t: tl.date.timeIntervalSince(start)) }
        }
    }
    func draw(_ ctx: GraphicsContext, t: Double) {
        for p in ps {
            let k = max(0, t - p.delay)
            if k >= 2.6 { continue }
            let y = -20 + 420 * k + 60 * k * k
            let x = p.x + p.drift * CGFloat(sin(k * 3))
            var c = ctx
            c.translateBy(x: x, y: CGFloat(y)); c.rotate(by: .degrees(p.spin * k)); c.opacity = max(0, 1 - k / 2.6)
            c.fill(Path(CGRect(x: -p.size / 2, y: -p.size / 4, width: p.size, height: p.size / 2)), with: .color(p.color))
        }
    }
}
