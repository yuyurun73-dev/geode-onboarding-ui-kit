import SwiftUI

/// 上の戻るボタンと進み具合の線
struct TopBar: View {
    let progress: Double; var dark = false; var back: () -> Void
    var body: some View {
        HStack(spacing: 18) {
            Button(action: back) { Image(systemName: "chevron.left").font(.system(size: 16, weight: .semibold)).frame(width: 36, height: 36) }
                .accessibilityLabel("戻る")
            ZStack(alignment: .leading) {
                Capsule().fill(dark ? .white.opacity(0.3) : OB.lineBG)
                Capsule().fill(dark ? .white : OB.ink).frame(width: max(14, 302 * progress)).animation(.easeOut(duration: 0.3), value: progress)
            }.frame(width: 302, height: 5)
        }
        .foregroundStyle(dark ? .white : OB.ink)
        .frame(width: 402, alignment: .leading).padding(.leading, 28).offset(y: 73)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// 案内役のキャラ。Resources の mascot.png を使う
struct Mascot: View {
    var size: CGFloat = 56
    var body: some View {
        ZStack {
            Circle().fill(LinearGradient(colors: [OB.c(0xEDEBFF), OB.c(0xDDF3F0)], startPoint: .top, endPoint: .bottom))
            if let ui = UIImage(named: "mascot") ?? Bundle.main.path(forResource: "mascot", ofType: "png").flatMap(UIImage.init(contentsOfFile:)) {
                Image(uiImage: ui).resizable().scaledToFit().padding(size * 0.12)
            }
        }.frame(width: size, height: size)
    }
}

/// 画面の下の「続ける」ボタン（ガラス）。ok が false の間は薄くなり、押しても進まない
struct NextButton: View {
    var title = "続ける"; let ok: Bool; var white = false; let action: () -> Void
    var body: some View {
        Button { guard ok else { return }; Haptic.tap(); action() } label: {
            OText(title).font(.system(size: 19, weight: .bold)).foregroundStyle(.white)
                .frame(width: 300, height: 58)
                .glassEffect(.regular.tint(OB.ink.opacity(ok ? 0.94 : 0.25)).interactive(ok), in: Capsule())
                .contentShape(Capsule())
        }.buttonStyle(Press()).accessibilityLabel(OSay(title)).accessibilityIdentifier("onbNext")
    }
}

/// 白い地
struct OnbBG: View {
    var body: some View { Color.white.frame(width: 402, height: 874).ignoresSafeArea() }
}

/// 質問の画面のひな形：見出し・補足・中身・続ける
/// auto に秒数を入れると、1つ選んだ後に自動で次へ進む
struct Q<Content: View>: View {
    let progress: Double; let q: String; var sub: String? = nil; let ok: Bool; var buttonY: CGFloat = 760
    var auto: Double? = nil
    let back: () -> Void; let next: () -> Void; @ViewBuilder var content: Content
    @State private var pick = 0
    @State private var left = false
    @State private var showNext: Bool
    init(_ progress: Double, _ q: String, sub: String? = nil, ok: Bool, buttonY: CGFloat = 760, auto: Double? = nil, back: @escaping () -> Void, next: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.progress = progress; self.q = q; self.sub = sub; self.ok = ok; self.buttonY = buttonY; self.auto = auto; _showNext = State(initialValue: auto == nil || ok); self.back = back; self.next = next; self.content = content()
    }
    var body: some View {
        ZStack(alignment: .top) {
            OnbBG()
            TopBar(progress: progress, back: { left = true; back() })
            VStack(spacing: 10) {
                OText(q).font(.system(size: 26, weight: .bold)).foregroundStyle(OB.ink).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                if let sub { OText(sub).font(.system(size: 16, weight: .semibold)).foregroundStyle(OB.sub).multilineTextAlignment(.center) }
            }
            .frame(width: 340).rise(0.02).offset(y: 120)
            content.environment(\.onbPicked, picked).frame(width: 402).offset(y: sub == nil ? 236 : 270)
            if showNext { NextButton(ok: ok) { if auto != nil { guard !left else { return }; left = true }; next() }.rise(0.22).offset(y: buttonY) }
        }.frame(width: 402, height: 874)
    }
    private func picked() {
        guard let auto, !left else { return }
        pick += 1; let mine = pick
        DispatchQueue.main.asyncAfter(deadline: .now() + auto) { if mine == pick, !left { left = true; next() } }
    }
}

/// 一択の部品が「選んだ」を Q に知らせるための値
extension EnvironmentValues { @Entry var onbPicked: () -> Void = {} }
