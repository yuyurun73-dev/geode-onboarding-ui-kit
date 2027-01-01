import SwiftUI

/// 大きな数字とスライダー
struct BigSlider: View {
    @Binding var value: Double; let range: ClosedRange<Double>; let step: Double; let label: String; let lo: String; let hi: String
    var body: some View {
        VStack(spacing: 40) {
            OText(label).font(.system(size: 48, weight: .heavy)).foregroundStyle(OB.ink).padding(.top, 150).contentTransition(.numericText())
            VStack(spacing: 10) {
                Slider(value: $value, in: range, step: step).tint(OB.line).frame(width: 310)
                    .onChange(of: value) { _, _ in Haptic.tap() }
                HStack { OText(lo); Spacer(); OText(hi) }.font(.system(size: 11)).foregroundStyle(OB.sub).frame(width: 330)
            }
        }
    }
}

/// 時間を選ぶと、1週間が順に埋まる
struct TimeSlots: View {
    @Binding var slot: Int?; @Binding var time: Date
    let items: [(String, String, Int, Int)] = [("☀️", "朝", 7, 0), ("🚃", "通勤", 8, 0), ("🍱", "昼休み", 12, 30), ("🌆", "夕方", 18, 30), ("🌙", "夜", 21, 0), ("🛏️", "寝る前", 23, 0)]
    @State private var lit = 0
    @Environment(\.onbPicked) private var picked
    var body: some View {
        VStack(spacing: 18) {
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(110), spacing: 12), count: 3), spacing: 10) {
                ForEach(items.indices, id: \.self) { i in
                    let it = items[i], on = slot == i
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { slot = i }
                        time = Calendar.current.date(bySettingHour: it.2, minute: it.3, second: 0, of: .now) ?? .now
                        Haptic.tap(); lightUp(); picked()
                    } label: {
                        VStack(spacing: 4) {
                            OText(it.0).font(.system(size: 26))
                            OText(it.1).font(.system(size: 13, weight: .bold)).foregroundStyle(OB.ink)
                            OText(String(format: "%d:%02d", it.2, it.3)).font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundStyle(on ? OB.acc : OB.sub)
                        }.frame(width: 110, height: 96).glassCard(on, 16)
                    }.buttonStyle(Press()).rise(0.08 + Double(i) * 0.04).accessibilityLabel(it.1)
                }
            }
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { d in
                        VStack(spacing: 4) {
                            ZStack {
                                Circle().fill(d < lit ? OB.c(0xFFE7D6) : .white).frame(width: 38, height: 38)
                                OText(d < lit ? "🔥" : "").font(.system(size: 18)).scaleEffect(d < lit ? 1 : 0.2)
                            }
                            OText(["月", "火", "水", "木", "金", "土", "日"][d]).font(.system(size: 10, weight: .semibold)).foregroundStyle(OB.sub)
                        }
                    }
                }
                OText(slot == nil ? "時間を選ぶと、1週間の目標が決まります" : "7日つづけると、ジオードの結晶がひとつ育ちます 💎").font(.system(size: 13, weight: .bold)).foregroundStyle(slot == nil ? OB.sub : OB.ink)
            }.padding(16).frame(width: 354).card(18).rise(0.35)
        }
    }
    func lightUp() {
        lit = 0
        for d in 1...7 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.09 * Double(d)) { withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { lit = d }; if d == 7 { Haptic.medium.impactOccurred() } } }
    }
}

/// 名前の入力
struct NameField: View {
    @Binding var name: String; var submit: () -> Void = {}
    @FocusState private var focus: Bool
    var body: some View {
        TextField("お名前", text: $name, prompt: OText("お名前").foregroundStyle(OB.sub)).font(.system(size: 20, weight: .semibold)).foregroundStyle(OB.ink).tint(OB.acc).padding(.horizontal, 18).frame(width: 354, height: 60)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.white).shadow(color: .black.opacity(0.08), radius: 10, y: 4))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(OB.ink, lineWidth: 2))
            .focused($focus).submitLabel(.done).onSubmit(submit).accessibilityIdentifier("nameField")
            .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { focus = true } }
    }
}
