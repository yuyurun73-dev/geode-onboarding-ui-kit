import SwiftUI

/// 2列の大きい選択肢（いくつでも）
struct Grid2: View {
    let items: [(String, String)]; @Binding var sel: Set<String>; var h: CGFloat = 124
    var body: some View {
        LazyVGrid(columns: [GridItem(.fixed(172), spacing: 10), GridItem(.fixed(172))], spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.element.1) { n, item in
                let (icon, raw) = item, label = raw.replacingOccurrences(of: "\n", with: "") 
                let on = sel.contains(label)
                Button { toggle(label) } label: {
                    VStack(spacing: 10) {
                        OText(icon).font(.system(size: 30))
                        OText(raw).font(.system(size: 15, weight: .semibold)).foregroundStyle(OB.ink).multilineTextAlignment(.center).lineLimit(2)
                    }
                    .frame(width: 172, height: h)
                    .overlay(alignment: .topTrailing) { if on { Image(systemName: "checkmark.circle.fill").font(.system(size: 20)).foregroundStyle(OB.acc).padding(10).transition(.scale.combined(with: .opacity)) } }
                    .glassCard(on, 18)
                }.buttonStyle(Press()).rise(0.08 + Double(n) * 0.04).accessibilityLabel(label)
            }
        }
    }
    func toggle(_ s: String) { withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { if sel.contains(s) { sel.remove(s) } else { sel.insert(s) } }; Haptic.tap() }
}

/// 3列の小さい選択肢（いくつでも）
struct Grid3: View {
    let items: [(String, String)]; @Binding var sel: Set<String>
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(110), spacing: 12), count: 3), spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.element.1) { n, item in
                let (icon, label) = item
                let on = sel.contains(label)
                Button { if on { sel.remove(label) } else { sel.insert(label) }; Haptic.tap() } label: {
                    VStack(spacing: 6) { OText(icon).font(.system(size: 24)); OText(label).font(.system(size: 13, weight: .medium)).foregroundStyle(OB.ink) }
                        .frame(width: 110, height: 74)
                        .glassCard(on, 12)
                }.buttonStyle(Press()).rise(0.08 + Double(n) * 0.04).accessibilityLabel(label)
            }
        }
    }
}

/// 3択（1つだけ）
struct Tri: View {
    @Binding var sel: Int?; let labels: [String]; var icons = ["❌", "🤔", "✅"]
    @Environment(\.onbPicked) private var picked
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { i in
                let n = i
                Button { sel = i; Haptic.tap(); picked() } label: {
                    VStack(spacing: 10) { OText(icons[i]).font(.system(size: 24)); OText(labels[i]).font(.system(size: 13, weight: .medium)).foregroundStyle(OB.ink) }
                        .frame(width: 111, height: 96)
                        .glassCard(sel == i, 12)
                }.buttonStyle(Press()).rise(0.08 + Double(n) * 0.05).accessibilityLabel(labels[i])
            }
        }
    }
}

/// 1列の選択肢（1つだけ）
struct PickList: View {
    let items: [String]; var icon: ((Int) -> AnyView)? = nil; @Binding var sel: Int?
    @Environment(\.onbPicked) private var picked
    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, s in
                let on = sel == i
                Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { sel = i }; Haptic.tap(); picked() } label: {
                    HStack(spacing: 13) { if let icon { icon(i) }; OText(s).font(.system(size: 16, weight: .semibold)).multilineTextAlignment(.leading); Spacer(); Image(systemName: on ? "checkmark.circle.fill" : "circle").foregroundStyle(on ? OB.acc : OB.c(0xD3D6DA)) }
                        .foregroundStyle(OB.ink).padding(.horizontal, 18).frame(width: 354, height: 56)
                        .glassCard(on, 14)
                }.buttonStyle(Press()).rise(0.08 + Double(i) * 0.04).accessibilityLabel(s)
            }
        }
    }
}

/// 丸いチップ（いくつでも）
struct ChipPick: View {
    let items: [String]; @Binding var sel: Set<String>
    var body: some View {
        FlowRows(spacing: 10, items: items) { s in
            let on = sel.contains(s)
            Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { if on { sel.remove(s) } else { sel.insert(s) } }; Haptic.tap() } label: {
                HStack(spacing: 6) {
                    if on { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                    OText(s).font(.system(size: 15, weight: .semibold))
                }.foregroundStyle(on ? OB.acc : OB.ink).padding(.horizontal, 16).frame(height: 46)
                .background(Capsule().fill(on ? OB.accLight : OB.opt)).overlay(Capsule().stroke(on ? OB.acc : .clear, lineWidth: 2))
            }.buttonStyle(Press()).accessibilityLabel(s)
        }.frame(width: 354)
    }
}

/// はみ出したら次の行へ送る並べ方
struct FlowRows<Content: View>: View {
    let spacing: CGFloat; let items: [String]; @ViewBuilder let cell: (String) -> Content
    var body: some View {
        FlowLayout(spacing: spacing) { ForEach(items, id: \.self) { cell($0) } }
    }
}

/// 1列のチェック（いくつでも）
struct CheckList: View {
    let items: [String]; @Binding var sel: Set<String>
    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.element) { n, s in
                let on = sel.contains(s)
                Button { if on { sel.remove(s) } else { sel.insert(s) }; Haptic.tap() } label: {
                    HStack { OText(s).font(.system(size: 15, weight: .medium)); Spacer(); Image(systemName: on ? "checkmark.circle.fill" : "circle").foregroundStyle(on ? OB.acc : OB.c(0xD3D6DA)) }
                        .foregroundStyle(OB.ink).padding(.horizontal, 16).frame(width: 354, height: 52)
                        .glassCard(on, 12)
                }.buttonStyle(Press()).rise(0.08 + Double(n) * 0.04).accessibilityLabel(s)
            }
        }
    }
}

/// 幅に入るだけ横に並べる Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > maxW, x > 0 { x = 0; y += row + spacing; row = 0 }
            x += s.width + spacing; row = max(row, s.height)
        }
        return CGSize(width: maxW, height: y + row)
    }
    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = b.minX, y = b.minY, row: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > b.maxX, x > b.minX { x = b.minX; y += row + spacing; row = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing; row = max(row, s.height)
        }
    }
}
