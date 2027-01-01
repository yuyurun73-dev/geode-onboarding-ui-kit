import SwiftUI
import UIKit

/// 色の一覧。ここを変えると全部の部品の色が変わる
enum OB {
    static func c(_ h: UInt32) -> Color { Color(red: Double((h >> 16) & 255) / 255, green: Double((h >> 8) & 255) / 255, blue: Double(h & 255) / 255) }
    static let ink = c(0x212A39)        // 文字・ボタン
    static let sub = c(0x878D93)        // 補足の文字
    static let opt = c(0xF7F7F7)        // 選択肢の地
    static let acc = c(0x00B5D6)        // 強調（選んだ枠・数字・アイコン）
    static let accLight = c(0xE1F8FC)   // 選んだ選択肢の地
    static let line = acc
    static let lineBG = c(0xEEEEF1)     // 進み具合の線の地
}

extension View {
    /// 選択肢の箱。選ぶと水色の枠と地になる
    func glassCard(_ on: Bool, _ r: CGFloat) -> some View {
        self.background(RoundedRectangle(cornerRadius: r, style: .continuous).fill(on ? OB.accLight : OB.opt))
            .overlay(RoundedRectangle(cornerRadius: r, style: .continuous).stroke(on ? OB.acc : .clear, lineWidth: 2))
            .scaleEffect(on ? 1.0 : 0.995).animation(.spring(response: 0.3, dampingFraction: 0.55), value: on)
    }
    /// ふつうの箱
    func card(_ r: CGFloat) -> some View {
        self.background(RoundedRectangle(cornerRadius: r, style: .continuous).fill(OB.opt))
    }
}

/// 押した時の軽い振動
@MainActor enum Haptic {
    static let medium = UIImpactFeedbackGenerator(style: .medium)
    static let light = UIImpactFeedbackGenerator(style: .light)
    static func tap() { light.impactOccurred() }
}

/// 文字を出す所は全部ここを通る。文言をサーバーから差し替えたい時は、この2つの中で置き換える
func OText(_ s: String) -> Text { Text(verbatim: s) }
func OSay(_ s: String) -> String { s }

/// 部品は 402×874pt の画面で作ってある。端末の大きさに合わせて、まとめて拡大・縮小する
struct Fit<C: View>: View {
    @ViewBuilder var content: C
    var body: some View {
        GeometryReader { g in
            let k = min(g.size.width / 402, g.size.height / 874)
            content.frame(width: 402, height: 874).scaleEffect(k).frame(width: g.size.width, height: g.size.height)
        }.background(Color.white).ignoresSafeArea().preferredColorScheme(.light)
    }
}
