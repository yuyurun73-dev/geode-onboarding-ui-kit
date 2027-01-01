import SwiftUI

/// 玉が坂を転がって器にたまる（重力・坂・玉どうしの当たりだけの簡単な物理）
final class BallSim {
    struct Ball { var p: CGPoint; var v: CGVector; let c: Color }
    var balls: [Ball] = []
    var last: Date?
    let r: CGFloat = 9
    let colors: [Color] = [0x30B6D8, 0x7B6CF0, 0x3FD0A0, 0xF29AC4, 0xF6C64A, 0x2E8BE6, 0x8FE3F0].map { OB.c($0) }
    lazy var segs: [(CGPoint, CGPoint)] = {
        var s: [(CGPoint, CGPoint)] = [(CGPoint(x: 10, y: 30), CGPoint(x: 250, y: 92)), (CGPoint(x: 330, y: 132), CGPoint(x: 120, y: 190))]
        let c = CGPoint(x: 175, y: 250), R: CGFloat = 118
        var prev = CGPoint(x: c.x - R, y: c.y)
        s.append((CGPoint(x: c.x - R, y: 150), prev))
        for i in 1...16 { let t = Double.pi * Double(i) / 16; let q = CGPoint(x: c.x - R * cos(t), y: c.y + R * 0.62 * sin(t)); s.append((prev, q)); prev = q }
        s.append((prev, CGPoint(x: c.x + R, y: 150)))
        return s
    }()
    func step(_ now: Date, target: Int) {
        let dt = min(1.0 / 30, now.timeIntervalSince(last ?? now)); last = now
        if balls.count < target, (balls.last.map { $0.p.x > 44 || $0.p.y > 40 } ?? true) {
            balls.append(Ball(p: CGPoint(x: 18, y: 6), v: CGVector(dx: 60, dy: 0), c: colors[balls.count % colors.count]))
        }
        for i in balls.indices where balls[i].p.y > 380 || balls[i].p.x < -20 || balls[i].p.x > 370 { balls[i].p = CGPoint(x: 18, y: 6); balls[i].v = CGVector(dx: 60, dy: 0) }
        let sub = 3; let h = CGFloat(dt) / CGFloat(sub)
        for _ in 0..<sub {
            for i in balls.indices {
                balls[i].v.dy += 900 * h
                balls[i].p.x += balls[i].v.dx * h; balls[i].p.y += balls[i].v.dy * h
                for (a, b) in segs {
                    let ab = CGVector(dx: b.x - a.x, dy: b.y - a.y), ap = CGVector(dx: balls[i].p.x - a.x, dy: balls[i].p.y - a.y)
                    let t = max(0, min(1, (ab.dx * ap.dx + ab.dy * ap.dy) / max(1e-6, ab.dx * ab.dx + ab.dy * ab.dy)))
                    let q = CGPoint(x: a.x + ab.dx * t, y: a.y + ab.dy * t)
                    var n = CGVector(dx: balls[i].p.x - q.x, dy: balls[i].p.y - q.y); let d = hypot(n.dx, n.dy)
                    if d < r && d > 0 {
                        n = CGVector(dx: n.dx / d, dy: n.dy / d)
                        balls[i].p.x += n.dx * (r - d); balls[i].p.y += n.dy * (r - d)
                        let vn = balls[i].v.dx * n.dx + balls[i].v.dy * n.dy
                        if vn < 0 { balls[i].v.dx -= 1.3 * vn * n.dx; balls[i].v.dy -= 1.3 * vn * n.dy }
                        balls[i].v.dx *= 0.995; balls[i].v.dy *= 0.995
                    }
                }
            }
            for i in balls.indices { for j in balls.indices where j > i {
                var n = CGVector(dx: balls[j].p.x - balls[i].p.x, dy: balls[j].p.y - balls[i].p.y); let d = hypot(n.dx, n.dy)
                if d < 2 * r && d > 0 {
                    n = CGVector(dx: n.dx / d, dy: n.dy / d); let o = (2 * r - d) / 2
                    balls[i].p.x -= n.dx * o; balls[i].p.y -= n.dy * o; balls[j].p.x += n.dx * o; balls[j].p.y += n.dy * o
                    let rv = (balls[j].v.dx - balls[i].v.dx) * n.dx + (balls[j].v.dy - balls[i].v.dy) * n.dy
                    if rv < 0 { let k = -1.2 * rv / 2; balls[i].v.dx -= k * n.dx; balls[i].v.dy -= k * n.dy; balls[j].v.dx += k * n.dx; balls[j].v.dy += k * n.dy }
                }
            } }
        }
    }
}

/// BallSim を描く。progress は 0〜1
struct BallLoader: View {
    let progress: Double
    @State private var sim = BallSim()
    var body: some View {
        TimelineView(.animation) { tl in
            SwiftUI.Canvas { ctx, _ in
                sim.step(tl.date, target: Int(progress * 46))
                var path = Path()
                for (a, b) in sim.segs.prefix(2) { path.move(to: a); path.addLine(to: b) }
                ctx.stroke(path, with: .color(OB.c(0xDADCE0)), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                var bowl = Path(); bowl.move(to: sim.segs[2].0); for s in sim.segs.dropFirst(2) { bowl.addLine(to: s.1) }
                ctx.stroke(bowl, with: .color(OB.c(0xDADCE0)), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                for b in sim.balls {
                    let rc = CGRect(x: b.p.x - sim.r, y: b.p.y - sim.r, width: sim.r * 2, height: sim.r * 2)
                    ctx.fill(Path(ellipseIn: rc), with: .color(b.c))
                    ctx.fill(Path(ellipseIn: rc.insetBy(dx: 4, dy: 4).offsetBy(dx: -2.5, dy: -2.5)), with: .color(.white.opacity(0.45)))
                }
            }
        }.frame(width: 350, height: 330)
    }
}
