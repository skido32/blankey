<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/icon-dark.svg">
    <img src="docs/icon-light.svg" width="72" height="72" alt="Blankey のアイコン（刻印のないキーキャップ）">
  </picture>
</p>

# Blankey

HHKB の無刻印キーボードでのタイピングを習得するための、macOS メニューバー常駐アプリです。
メニューバーのアイコン（刻印のないキーキャップ）をクリックすると、いつでもキー配列を確認できます。

| 英語配列 | 日本語配列 |
|---|---|
| <img src="docs/keyboard.png" width="400" alt="英語配列のキーボード図"> | <img src="docs/keyboard-jis.png" width="400" alt="日本語配列のキーボード図"> |

## 機能

- **配列表示**: HHKB のキー配列をキーボード図で表示
- **配列切り替え**: 英語配列 / 日本語配列 をウィンドウ上部で切り替え（選択は次回起動時も保持）
- **押下ハイライト**: ウィンドウを開いた状態でキーを押すと、該当キーが光る
- **Shift 記号表示**: 記号・数字キーは上段に Shift 時の記号、下段に通常の文字を表示。Shift を押している間は上段を強調
- **Fnレイヤー表示**: トグルで矢印キー・F1〜F12 などの Fn 割り当てを表示
- **DIPスイッチ設定**: 本体裏の DIP スイッチ（SW1〜SW6）と同じ設定にすると、モード（HHK / Win / Mac）や Delete・◇・Alt の割り当てが表示に反映される
- **ラベル非表示モード**: キーの文字を隠し、押したキーだけ表示。無刻印の答え合わせ練習用
- **最後に押したキー**: 直前に押したキーと、入力された記号を表示

### DIPスイッチ設定画面

<img src="docs/settings.png" width="640" alt="DIPスイッチ設定の画面">

## インストール

1. [Releases](https://github.com/skido32/blankey/releases/latest) から `Blankey.zip` をダウンロードして展開する
2. `Blankey.app` を「アプリケーション」フォルダに移動する
3. `Blankey.app` を開く

### 初回に「開発元を確認できない」と表示された場合

Blankey は Apple の公証を受けていないため、初めて開くときに警告が表示されます。次の手順で開いてください（2回目からは通常どおり開けます）。

- **macOS 15 Sequoia 以降**
  1. 警告が出たら「完了」を押して閉じる
  2. 「システム設定」→「プライバシーとセキュリティ」を開く
  3. 下のほうにある「"Blankey"は Mac を保護するためにブロックされました」の横の「このまま開く」を押す
  4. 確認の画面で「このまま開く」を押し、パスワードまたは Touch ID で許可する
- **macOS 14 Sonoma 以前**
  - Finder で `Blankey.app` を右クリックして「開く」を選び、確認の画面で「開く」を押す
- **ターミナルを使う場合**
  ```sh
  xattr -dr com.apple.quarantine /Applications/Blankey.app
  ```

## 動作環境

- macOS 13 (Ventura) 以降
- Apple シリコン搭載の Mac（配布版。Intel Mac はソースからビルドしてください）
- Xcode または Command Line Tools（`swiftc` が使えること）

```sh
xcode-select --install   # 未導入の場合
```

## ソースからビルドする

```sh
./build.sh
open Blankey.app
```

`Blankey.app` を `/Applications` にコピーすれば、通常のアプリとして使えます。
ログイン時に自動起動したい場合は、「システム設定 > 一般 > ログイン項目」に追加してください。

### 配布用の zip を作る

```sh
./release.sh
```

`dist/Blankey.zip` ができます。キーチェーンに「Developer ID Application」証明書があれば署名と Apple の公証まで行い、なければ署名なし（アドホック署名のみ）で作ります。

署名・公証する場合は、初回のみ公証用の認証情報を保存しておきます。

```sh
xcrun notarytool store-credentials "blankey-notary"
```

## 使い方

1. メニューバーのアイコン（刻印のないキーキャップ）をクリックしてウィンドウを開く
2. 上部で使っている配列（英語配列 / 日本語配列）を選ぶ
3. キーを押すと、キーボード図上の該当キーが光る
4. 下部のトグルで表示を切り替える
   - **Fnレイヤー**: Fn と組み合わせたときの割り当てを表示
   - **ラベル表示**: オフにすると文字が隠れ、押したキーだけ表示される
5. 歯車ボタンで DIP スイッチ設定を開き、本体裏のスイッチと同じにする
6. ウィンドウの外をクリックすると閉じる。終了は「終了」ボタンから

> キーの検出は、このウィンドウを開いている間だけ有効です（アクセシビリティ等の権限は不要）。

## ファイル構成

| ファイル | 内容 |
|---|---|
| `main.swift` | アプリ本体（SwiftUI + AppKit） |
| `Info.plist` | アプリ設定（Dock にアイコンを出さない `LSUIElement` など） |
| `build.sh` | `swiftc` でコンパイルし `.app` を組み立てるスクリプト |
| `release.sh` | 配布用の zip を作るスクリプト（証明書があれば署名・公証も行う） |
| `LICENSE` | ライセンス（MIT） |
| `docs/` | README 用の画像（スクリーンショット、アイコン） |

## カスタマイズ

### 配列パターンを追加する

`main.swift` の `HHKBLayout` に `case` を追加し、`displayName` と `rows` を定義すると、
ウィンドウ上部の切り替えに自動で表示されます。

キーは `KeyBuilder` で定義します。

```swift
k("A", "Vol−", code: 0)            // 表記, Fnレイヤー表記, macOS の仮想キーコード
k("Tab", "Caps", w: 1.5, code: 48) // w: キー幅（1u = 1.0）。各行の合計を 15 にそろえる
```

Shift 時の記号は、配列ごとに `KeyBuilder(shiftMap:)` へ「通常の文字 → Shift 時の記号」の対応で渡します。

### DIP スイッチと Fn レイヤー

HHKB Professional HYBRID / HYBRID Type-S の公式ユーザーズガイド
（[P3PC-6641-05EN](https://origin.pfultd.com/downloads/hhkb/manual/P3PC-6641-05EN.pdf)）に基づいています。

| スイッチ | 内容 |
|---|---|
| SW1・SW2 | OFF/OFF: HHKモード、ON/OFF: Winモード、SW2 が ON: Macモード |
| SW3 | ON で Delete キーが BS になる（Macモードでは無効で、常に BS） |
| SW4 | ON で 左◇ が Fn になる |
| SW5 | ON で ◇ と Alt を入れ替える |
| SW6 | ON で 省電力を無効にする（表示には影響しない） |

反映処理は `main.swift` の `applyDip`、Fn の割り当ては各キー定義の第 2 引数にあります。

### スクリーンショットの更新

README の画像は、次のコマンドで撮り直せます（`docs/` に `keyboard.png` と `settings.png` を書き出して終了します）。
撮影時に保存されている配列で撮られるので、日本語配列の画像（`keyboard-jis.png`）は、日本語配列を選んだ状態で撮って名前を変えてください。

```sh
./build.sh
./Blankey.app/Contents/MacOS/Blankey --snapshot "$(pwd)/docs"
```

### 見た目

- メニューバーのアイコン: `main.swift` の `makeMenuBarIcon()`（刻印のないキーキャップをコードで描画）。README 用の同じ形の SVG は `docs/icon-light.svg` / `docs/icon-dark.svg`

- 角丸の大きさ: `AppDelegate` の `cornerRadius`
- キーの大きさ: `KeyboardView` の `unit`

## 既知の注意点

- 日本語配列の最下段（修飾キー・`英数` / `かな`・矢印キーの並びと幅）は、実機と異なる可能性があります
- マルチメディアキー（Fn + A/S/D/F の音量・ミュート・Eject）がどのモードで使えるかは、マニュアルの表から読み取れなかったため推定です（HHKモードでは非表示、Eject は Macモードのみ）
- Fn + Esc（Power）、Fn + 右◇（Stop）は未対応です
- Fn キー自体は HHKB 側で処理されて macOS に届かないため、Fn キーは光りません

## 今後の予定

- 出題モード（ランダムに出るキーを打ち、正誤と反応時間を記録）
- グローバルホットキーでの表示
- 苦手キーの集計と、苦手キーを多めに出す出題

## ライセンス

[MIT License](LICENSE) © 2026 skido32

## 商標について

Blankey は個人が開発した非公式ツールで、株式会社 PFU とは関係ありません。
HHKB および Happy Hacking Keyboard は株式会社 PFU の登録商標です。
