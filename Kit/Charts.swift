import SwiftUI

/// 2本の線で今後の見通しを比べるグラフ。start＝今の数、perDay＝1日に増える数
struct ProjectionChart: View {
    let start: Int; let perDay: Double
    @State private var t = 0.0
    var body: some View {
        GeometryReader { g in
            let L: CGFloat = 20, R: CGFloat = 92, T: CGFloat = 30, B: CGFloat = 34
            let w = g.size.width - L - R, h = g.size.height - T - B
            let s0 = Double(start)
            let geode: (Double) -> Double = { d in s0 + perDay * 90 * (1 - pow(1 - d / 90, 1.6)) }
            let flat: (Double) -> Double = { d in s0 * (1 + 0.04 * d / 90) }
            let end = geode(90), endFlat = flat(90)
            let goal = Double(start < 3000 ? 3000 : 6500)
            let showGoal = goal > s0 && goal <= end * 1.25
            let hi0 = showGoal ? max(end, goal) : end
            let lo = s0 - (hi0 - s0) * 0.18, hi = hi0 + (hi0 - s0) * 0.10
            let y: (Double) -> CGFloat = { T + h * CGFloat(1 - ($0 - lo) / (hi - lo)) }
            let x: (Double) -> CGFloat = { L + w * CGFloat($0 / 90) }
            let cross = showGoal ? (0...90).first { geode(Double($0)) >= goal } : nil
            let f = Date.FormatStyle(locale: Locale(identifier: "ja_JP")).month(.defaultDigits).day()
            ZStack(alignment: .topLeading) {
                ForEach([(0.0, "今日"), (30.0, "1ヶ月"), (60.0, "2ヶ月"), (90.0, "3ヶ月")], id: \.1) { d, lab in
                    Path { p in p.move(to: CGPoint(x: x(d), y: T)); p.addLine(to: CGPoint(x: x(d), y: T + h)) }.stroke(OB.c(0xEEEEF2), lineWidth: 1)
                    OText(lab).font(.system(size: 12, weight: .bold)).foregroundStyle(d == 90 ? OB.ink : OB.sub).position(x: x(d), y: T + h + 17)
                }
                if showGoal {
                    Path { p in p.move(to: CGPoint(x: L, y: y(goal))); p.addLine(to: CGPoint(x: L + w, y: y(goal))) }.stroke(OB.c(0xF0553A).opacity(0.8), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    OText(start < 3000 ? "日常会話 3,000語" : "映画・ドラマ 6,500語").font(.system(size: 11, weight: .bold)).foregroundStyle(OB.c(0xF0553A)).position(x: L + 58, y: y(goal) - 10)
                }
                Path { p in
                    let e = 90 * t
                    p.move(to: CGPoint(x: x(0), y: y(flat(0))))
                    for d in stride(from: 0.0, through: e, by: 1.5) { p.addLine(to: CGPoint(x: x(d), y: y(geode(d)))) }
                    for d in stride(from: e, through: 0, by: -1.5) { p.addLine(to: CGPoint(x: x(d), y: y(flat(d)))) }
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [OB.acc.opacity(0.30), OB.acc.opacity(0.08)], startPoint: .top, endPoint: .bottom))
                Path { p in p.move(to: CGPoint(x: x(0), y: y(flat(0)))); for d in stride(from: 1.5, through: 90 * t, by: 1.5) { p.addLine(to: CGPoint(x: x(d), y: y(flat(d)))) } }
                    .stroke(OB.c(0xA8ABB2), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 6]))
                Path { p in p.move(to: CGPoint(x: x(0), y: y(geode(0)))); for d in stride(from: 1.5, through: 90 * t, by: 1.5) { p.addLine(to: CGPoint(x: x(d), y: y(geode(d)))) } }
                    .stroke(OB.acc, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                ForEach([30.0, 60.0], id: \.self) { d in
                    Circle().fill(OB.acc).frame(width: 9, height: 9).position(x: x(d), y: y(geode(d))).opacity(t >= d / 90 ? 1 : 0)
                }
                Circle().fill(.white).frame(width: 14, height: 14).overlay(Circle().stroke(OB.ink, lineWidth: 3)).position(x: x(0), y: y(s0))
                OText("いま \(start.formatted())語").font(.system(size: 12, weight: .heavy)).foregroundStyle(OB.ink)
                    .position(x: x(0) + 50, y: y(s0) + 20)
                Group {
                    Circle().fill(OB.acc).frame(width: 14, height: 14).overlay(Circle().stroke(.white, lineWidth: 3)).position(x: x(90), y: y(end))
                    VStack(alignment: .leading, spacing: 0) {
                        OText("\(Int(end).formatted())語").font(.system(size: 16, weight: .heavy).monospacedDigit()).foregroundStyle(OB.acc)
                        OText("ジオード").font(.system(size: 10, weight: .bold)).foregroundStyle(OB.acc)
                    }.position(x: x(90) + 46, y: y(end))
                    VStack(alignment: .leading, spacing: 0) {
                        OText("\(Int(endFlat).formatted())語").font(.system(size: 13, weight: .bold).monospacedDigit()).foregroundStyle(OB.sub)
                        OText("いまのまま").font(.system(size: 10, weight: .bold)).foregroundStyle(OB.sub)
                    }.position(x: x(90) + 44, y: max(y(endFlat), y(end) + 44))
                }.opacity(t >= 1 ? 1 : 0)
                if let c = cross {
                    let cd = Double(c)
                    OText("\(Calendar.current.date(byAdding: .day, value: c, to: .now)!.formatted(f))ごろ届く").font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 5).background(Capsule().fill(OB.c(0xF0553A)))
                        .position(x: min(max(x(cd), L + 60), L + w - 40), y: y(goal) - 30).opacity(t >= cd / 90 ? 1 : 0)
                }
            }
        }
        .onAppear { withAnimation(.easeInOut(duration: 2.0).delay(0.3)) { t = 1 } }
    }
}
