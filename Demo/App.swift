import SwiftUI

@main struct KitApp: App {
    // 起動の引数「-screen 名前」で、その画面から開ける
    private let first = ProcessInfo.processInfo.arguments.firstIndex(of: "-screen").flatMap { i in
        ProcessInfo.processInfo.arguments.dropFirst(i + 1).first.flatMap(Screen.init(rawValue:))
    }
    var body: some Scene { WindowGroup { Fit { Flow(step: first ?? .welcome) } } }
}

enum Screen: String, CaseIterable {
    case welcome, grid, list, tri, chips, interests, check, slider, time, name, loading, chart, end
}

/// 部品を使った見本のオンボ。答えはこの画面の中だけで持ち、どこにも保存・送信しない
struct Flow: View {
    @State var step: Screen
    @State private var wave: Screen?
    @State private var reasons: Set<String> = []
    @State private var age: Int?
    @State private var tri: Int?
    @State private var tried: Set<String> = []
    @State private var likes: Set<String> = []
    @State private var tests: Set<String> = []
    @State private var minutes = 15.0
    @State private var slot: Int?
    @State private var time = Date()
    @State private var name = ""

    private var progress: Double { Double(Screen.allCases.firstIndex(of: step)!) / Double(Screen.allCases.count - 1) }
    private func next() {
        let all = Screen.allCases, i = all.firstIndex(of: step)!
        let n = all[(i + 1) % all.count]
        if n == .loading { wave = n } else { withAnimation(.easeInOut(duration: 0.25)) { step = n } }
    }
    private func back() {
        let i = Screen.allCases.firstIndex(of: step)!
        if i > 0 { withAnimation(.easeInOut(duration: 0.25)) { step = Screen.allCases[step == .chart ? i - 2 : i - 1] } }
    }

    var body: some View {
        ZStack {
            page.id(step).transition(.opacity)
            if let w = wave { WaveRun(onCovered: { step = w }, onDone: { wave = nil }) }
        }.frame(width: 402, height: 874).clipped()
    }

    @ViewBuilder private var page: some View {
        switch step {
        case .welcome: WelcomeSample(next: next)
        case .grid:
            Q(progress, "英語を勉強したい\n理由は何ですか？", ok: !reasons.isEmpty, back: back, next: next) {
                Grid2(items: [("🗣️", "話せるように\nなりたい"), ("💼", "仕事・ビジネス"), ("📝", "テスト対策"), ("🧳", "留学・ワーホリ"), ("🌏", "海外旅行"), ("✨", "趣味・その他")], sel: $reasons)
            }
        case .list:
            Q(progress, "年齢を教えてください", ok: age != nil, auto: 0.45, back: back, next: next) {
                PickList(items: ["10代", "20代", "30代", "40代", "50代〜", "答えない"], sel: $age)
            }
        case .tri:
            Q(progress, "こんな経験はありませんか？", sub: "覚えた単語をすぐ忘れてしまう", ok: tri != nil, auto: 0.45, back: back, next: next) {
                Tri(sel: $tri, labels: ["いいえ", "わからない", "はい"])
            }
        case .chips:
            Q(progress, "これまでに試したものは？", sub: "いくつでも選べます", ok: !tried.isEmpty, back: back, next: next) {
                ChipPick(items: ["中高の授業", "単語帳", "英語アプリ", "オンライン英会話", "英会話教室", "留学", "動画・洋画"], sel: $tried)
            }
        case .interests:
            Q(progress, "興味があるものを\n3つ以上選んでください。", ok: likes.count >= 3, back: back, next: next) {
                Grid3(items: [("✈️", "旅行"), ("🍣", "食べ物"), ("🎬", "映画"), ("🎵", "音楽"), ("🎮", "ゲーム"), ("📱", "SNS"), ("⚽", "スポーツ"), ("🍳", "料理"), ("📷", "写真"), ("🐶", "動物"), ("🎨", "アート"), ("📚", "本")], sel: $likes)
            }
        case .check:
            Q(progress, "受けたことのある検定を\n全て選択してください。", ok: true, back: back, next: next) {
                CheckList(items: ["検定 A", "検定 B", "検定 C", "検定 D", "まだ受けていません"], sel: $tests)
            }
        case .slider:
            Q(progress, "1日、何分なら\n続けられますか？", ok: true, back: back, next: next) {
                BigSlider(value: $minutes, range: 5...60, step: 5, label: "\(Int(minutes))分", lo: "5", hi: "60")
            }
        case .time:
            Q(progress, "いつ学習しますか？", sub: "続けやすい時間を1つ選んでください。", ok: slot != nil, auto: 1.3, back: back, next: next) { TimeSlots(slot: $slot, time: $time) }
        case .name:
            Q(progress, "お名前は何ですか？", ok: !name.isEmpty, buttonY: 312, back: back, next: next) { NameField(name: $name, submit: { if !name.isEmpty { next() } }) }
        case .loading: LoadingSample(done: next)
        case .chart:
            ZStack(alignment: .top) {
                OnbBG(); TopBar(progress: progress, back: back)
                OText("3ヶ月後の見通し").font(.system(size: 26, weight: .bold)).foregroundStyle(OB.ink).rise().offset(y: 120)
                ProjectionChart(start: 1800, perDay: 15).frame(width: 370, height: 360).offset(y: 200)
                OText("見本の数字です").font(.system(size: 13)).foregroundStyle(OB.sub).offset(y: 590)
                NextButton(ok: true, action: next).offset(y: 760)
            }.frame(width: 402, height: 874)
        case .end:
            ZStack(alignment: .top) {
                OnbBG(); Confetti()
                VStack(spacing: 18) {
                    Mascot(size: 120)
                    OText("準備ができました").font(.system(size: 28, weight: .bold)).foregroundStyle(OB.ink)
                    CountUp(to: 1350)
                }.offset(y: 220)
                NextButton(title: "最初から見る", ok: true, action: next).offset(y: 760)
            }.frame(width: 402, height: 874)
        }
    }
}

/// ジオードの中に、単語ごとに色の層が積もる
struct WelcomeSample: View {
    let next: () -> Void
    private let words: [(String, UInt32, CGFloat)] = [("through", 0x30B6D8, 600), ("under", 0x7B6CF0, 560), ("get over", 0x3FD0A0, 515), ("melt", 0xF29AC4, 470),
        ("pour", 0xF6C64A, 425), ("whisper", 0x2E8BE6, 380), ("puddle", 0x8FE3F0, 335), ("stretch", 0xB58CF5, 290), ("lantern", 0x5ED6B0, 250)]
    @State private var step = -1
    @State private var tops: [CGFloat] = []
    @State private var phase: CGFloat = 0
    var body: some View {
        ZStack(alignment: .topLeading) {
            OnbBG()
            if words.indices.contains(step) {
                OText(words[step].0).font(.system(size: 30, weight: .heavy, design: .rounded)).foregroundStyle(OB.c(words[step].1))
                    .frame(width: 402).offset(y: 112).id(step).transition(.scale(scale: 0.6).combined(with: .opacity))
            }
            OText("英語は、コアイメージで\n覚えるほど上手くなる").font(.system(size: 28, weight: .bold)).foregroundStyle(OB.ink).multilineTextAlignment(.center)
                .frame(width: 402).offset(y: 160)
            GeodeFill(colors: words.prefix(tops.count).map(\.1), tops: tops, phase: phase).offset(x: 40, y: 250)
            NextButton(title: "はじめる", ok: true, action: next).frame(width: 402).offset(y: 751)
        }
        .frame(width: 402, height: 874)
        .task {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) { phase = .pi * 2 }
            try? await Task.sleep(for: .milliseconds(450))
            for i in words.indices {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { step = i }
                tops.append(874)
                withAnimation(.timingCurve(0.2, 0.9, 0.3, 1.1, duration: 0.4)) { tops[i] = words[i].2 }
                Haptic.tap()
                try? await Task.sleep(for: .milliseconds(600))
                if Task.isCancelled { return }
            }
            withAnimation(.easeOut(duration: 0.3)) { step = words.count }
        }
    }
}

struct LoadingSample: View {
    let done: () -> Void
    @State private var p = 0.0
    var body: some View {
        ZStack(alignment: .top) {
            OnbBG()
            OText("プランを作っています").font(.system(size: 26, weight: .bold)).foregroundStyle(OB.ink).offset(y: 120)
            OText("\(Int(p * 100))%").font(.system(size: 40, weight: .heavy, design: .rounded)).foregroundStyle(OB.ink).monospacedDigit().offset(y: 178)
            BallLoader(progress: p).offset(y: 270)
        }.frame(width: 402, height: 874)
        .task {
            for i in 1...120 { try? await Task.sleep(for: .milliseconds(50)); if Task.isCancelled { return }; p = Double(i) / 120 }
            try? await Task.sleep(for: .milliseconds(600)); if !Task.isCancelled { done() }
        }
    }
}
