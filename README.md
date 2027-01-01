# ジオード オンボーディング UIキット

英単語アプリ「ジオード」のオンボーディングで使っている部品を、単独で動く形にした SwiftUI のキットです。

## 動かし方

1. `OnboardingKit.xcodeproj` を Xcode で開く（iOS 26 以上のシミュレータ）
2. 実行すると、見本のオンボが最初から最後まで動く

外部のライブラリ・サーバー・鍵は使っていません。答えの保存も送信もしません。
起動の引数に `-screen chart` のように書くと、その画面から開けます（名前は `Demo/App.swift` の `Screen`）。実機で動かす時は、自分のチームで署名してください。

## 部品

| ファイル | 中身 |
|---|---|
| `Kit/Theme.swift` | 色の一覧 `OB`、箱の見た目、画面の大きさに合わせる `Fit` |
| `Kit/Layout.swift` | 質問画面のひな形 `Q`、戻ると進み具合 `TopBar`、`NextButton`、`Mascot` |
| `Kit/Choices.swift` | `Grid2`・`Grid3`・`Tri`・`PickList`・`ChipPick`・`CheckList` |
| `Kit/Inputs.swift` | `BigSlider`・`TimeSlots`・`NameField` |
| `Kit/Motion.swift` | 浮かんで出る `.rise()`、波の切り替え `WaveRun`、`CountUp`、`Confetti` |
| `Kit/Geode.swift` | 色の層が積もる石 `GeodeFill` |
| `Kit/Loading.swift` | 玉が転がる読み込み `BallLoader` |
| `Kit/Charts.swift` | 見通しのグラフ `ProjectionChart` |

![部品の一覧](screens/kit.png)

## 使い方

```swift
@State private var reasons: Set<String> = []

Fit {
    Q(0.3, "英語を勉強したい\n理由は何ですか？", ok: !reasons.isEmpty, back: { }, next: { }) {
        Grid2(items: [("💼", "仕事"), ("🌏", "旅行")], sel: $reasons)
    }
}
```

- 1つだけ選ぶ質問は、`Q` に `auto: 0.45` を付けると「続ける」を押さずに次へ進みます。
- 部品は 402×874pt の画面に合わせて作ってあります。`Fit` で包むと、端末の大きさに合わせて全体が拡大・縮小します。
- 明るい画面だけに対応しています。

## 決めている数値

| 項目 | 値 |
|---|---|
| 文字・ボタン | `#212A39` |
| 補足の文字 | `#878D93` |
| 強調 / 選んだ地 | `#00B5D6` / `#E1F8FC` |
| 選択肢の地 | `#F7F7F7` |
| 見出し / 補足 / ボタンの文字 | 26pt 太字 / 16pt / 19pt 太字 |
| 続けるボタン | 300×58pt、上から 760pt |
| 2列の選択肢 | 172×124pt、角丸 18pt、間 10pt |
| 出てくる動き | spring 0.55 / 0.86、1つごとに 0.04秒ほどずらす |

## 実際のアプリの画面（一部）

本物のアプリの画面です。石を割る画面や話すテストなど、このキットにコードが入っていない画面もあります。

![実際のアプリの画面](screens/app.png)

1枚ずつの画像は `screens/` にあります。

## お願い

友人との共有用です。画像・文言・キャラクターはジオードの物なので、そのまま別のアプリに使ったり、再配布したりしないでください。
