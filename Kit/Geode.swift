import SwiftUI

/// 角ばった岩の形
struct GeodeShape: Shape {
    var inset: CGFloat = 0
    func path(in r0: CGRect) -> Path {
        let r = r0.insetBy(dx: inset, dy: inset)
        let pts: [(CGFloat, CGFloat)] = [(0.46, 0.02), (0.78, 0.08), (0.97, 0.34), (0.94, 0.70), (0.74, 0.95), (0.38, 0.99), (0.10, 0.84), (0.02, 0.52), (0.16, 0.16)]
        let P = pts.map { CGPoint(x: r.minX + r.width * $0.0, y: r.minY + r.height * $0.1) }
        var p = Path()
        let m = CGPoint(x: (P[P.count - 1].x + P[0].x) / 2, y: (P[P.count - 1].y + P[0].y) / 2)
        p.move(to: m)
        for i in 0..<P.count { p.addArc(tangent1End: P[i], tangent2End: P[(i + 1) % P.count], radius: 26) }
        p.closeSubpath(); return p
    }
}

/// 岩の断面の中に、色の層が下から積もる
struct GeodeFill: View {
    var colors: [UInt32]; var tops: [CGFloat]; var phase: CGFloat
    var body: some View {
        ZStack {
            GeodeShape().fill(OB.c(0xD9D8DE))
            GeodeShape(inset: 6).fill(OB.c(0xEDECF0))
            ZStack(alignment: .topLeading) {
                Rectangle().fill(OB.c(0xF6F5F8))
                ForEach(Array((0..<min(colors.count, tops.count)).reversed()), id: \.self) { i in
                    WavyTop(top: tops[i] - 250, amp: 4, phase: phase + CGFloat(i)).fill(OB.c(colors[i]))
                }
            }
            .frame(width: 322, height: 420)
            .mask(GeodeShape(inset: 26))
        }
        .frame(width: 322, height: 420)
    }
}
