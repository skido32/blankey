import SwiftUI
import AppKit
import Combine

// MARK: - キー定義

struct Key: Identifiable {
    var id: String          // 一意なID
    var label: String       // 通常レイヤーの表記
    var fn: String?         // Fnレイヤーの表記（なければnil）
    var shift: String?      // Shift を押したときの記号（なければnil）
    var width: CGFloat      // 1u = 1.0
    var keyCode: UInt16?    // macOS の仮想キーコード
}

/// 配列ごとの Shift 記号表を使ってキーを作るヘルパー
struct KeyBuilder {
    let shiftMap: [String: String]
    func callAsFunction(_ label: String, _ fn: String? = nil, w: CGFloat = 1, code: UInt16?, id: String? = nil) -> Key {
        Key(id: id ?? label, label: label, fn: fn, shift: shiftMap[label], width: w, keyCode: code)
    }
}

/// 配列パターン。ここに case と rows を足せば設定の選択肢が増える。
/// Fnレイヤーは HHKB Professional 系（Macモード）の標準配列。機種・DIPスイッチ設定で異なる場合は書き換える。
enum HHKBLayout: String, CaseIterable, Identifiable {
    case us
    case jis

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .us:  return "英語配列"
        case .jis: return "日本語配列"
        }
    }

    var rows: [[Key]] {
        switch self {
        case .us:  return usRows
        case .jis: return jisRows
        }
    }
}

// MARK: 英語配列（US）

private let usKey = KeyBuilder(shiftMap: [
    "1": "!", "2": "@", "3": "#", "4": "$", "5": "%", "6": "^", "7": "&", "8": "*",
    "9": "(", "0": ")", "-": "_", "=": "+", "\\": "|", "`": "~",
    "[": "{", "]": "}", ";": ":", "'": "\"", ",": "<", ".": ">", "/": "?",
])

private let usRows: [[Key]] = {
    let k = usKey
    return [
        [
            k("Esc", code: 53),
            k("1", "F1", code: 18), k("2", "F2", code: 19), k("3", "F3", code: 20),
            k("4", "F4", code: 21), k("5", "F5", code: 23), k("6", "F6", code: 22),
            k("7", "F7", code: 26), k("8", "F8", code: 28), k("9", "F9", code: 25),
            k("0", "F10", code: 29), k("-", "F11", code: 27), k("=", "F12", code: 24),
            k("\\", "Ins", code: 42), k("`", "Del", code: 50),
        ],
        [
            k("Tab", "Caps", w: 1.5, code: 48),
            k("Q", code: 12), k("W", code: 13), k("E", code: 14), k("R", code: 15),
            k("T", code: 17), k("Y", code: 16), k("U", code: 32),
            k("I", "PrtSc", code: 34), k("O", "ScrLk", code: 31), k("P", "Pause", code: 35),
            k("[", "↑", code: 33), k("]", code: 30),
            k("Delete", "BS", w: 1.5, code: 51),
        ],
        [
            k("Control", w: 1.75, code: 59),
            k("A", "Vol−", code: 0), k("S", "Vol+", code: 1), k("D", "Mute", code: 2),
            k("F", "Eject", code: 3), k("G", code: 5),
            k("H", "*", code: 4), k("J", "/", code: 38), k("K", "Home", code: 40),
            k("L", "PgUp", code: 37), k(";", "←", code: 41), k("'", "→", code: 39),
            k("Return", "Enter", w: 2.25, code: 36),
        ],
        [
            k("Shift", w: 2.25, code: 56, id: "LShift"),
            k("Z", code: 6), k("X", code: 7), k("C", code: 8), k("V", code: 9), k("B", code: 11),
            k("N", "+", code: 45), k("M", "−", code: 46),
            k(",", "End", code: 43), k(".", "PgDn", code: 47), k("/", "↓", code: 44),
            k("Shift", w: 1.75, code: 60, id: "RShift"),
            k("Fn", w: 1, code: nil),
        ],
        [
            k("", w: 1.5, code: nil, id: "pad1"),
            k("⌥", w: 1, code: 58, id: "LOpt"),
            k("⌘", w: 1.5, code: 55, id: "LCmd"),
            k("", w: 6, code: 49, id: "Space"),
            k("⌘", w: 1.5, code: 54, id: "RCmd"),
            k("⌥", w: 1, code: 61, id: "ROpt"),
            k("", w: 1.5, code: nil, id: "pad2"),
        ],
    ]
}()

// MARK: 日本語配列（JIS）

private let jisKey = KeyBuilder(shiftMap: [
    "1": "!", "2": "\"", "3": "#", "4": "$", "5": "%", "6": "&", "7": "'", "8": "(",
    "9": ")", "-": "=", "^": "~", "¥": "|",
    "@": "`", "[": "{", ";": "+", ":": "*", "]": "}",
    ",": "<", ".": ">", "/": "?", "\\": "_",
])

private let jisRows: [[Key]] = {
    let k = jisKey
    return [
        [
            k("Esc", code: 53),
            k("1", "F1", code: 18), k("2", "F2", code: 19), k("3", "F3", code: 20),
            k("4", "F4", code: 21), k("5", "F5", code: 23), k("6", "F6", code: 22),
            k("7", "F7", code: 26), k("8", "F8", code: 28), k("9", "F9", code: 25),
            k("0", "F10", code: 29), k("-", "F11", code: 27), k("^", "F12", code: 24),
            k("¥", "Ins", code: 93), k("BS", "BS", code: 51, id: "Delete"),
        ],
        [
            k("Tab", "Caps", w: 1.5, code: 48),
            k("Q", code: 12), k("W", code: 13), k("E", code: 14), k("R", code: 15),
            k("T", code: 17), k("Y", code: 16), k("U", code: 32),
            k("I", "PrtSc", code: 34), k("O", "ScrLk", code: 31), k("P", "Pause", code: 35),
            k("@", "↑", code: 33), k("[", code: 30),
            k("Enter", w: 1.5, code: 36, id: "EnterTop"),
        ],
        [
            k("Control", w: 1.75, code: 59),
            k("A", "Vol−", code: 0), k("S", "Vol+", code: 1), k("D", "Mute", code: 2),
            k("F", "Eject", code: 3), k("G", code: 5),
            k("H", "*", code: 4), k("J", "/", code: 38), k("K", "Home", code: 40),
            k("L", "PgUp", code: 37), k(";", "←", code: 41), k(":", "→", code: 39),
            k("]", code: 42),
            k("", w: 1.25, code: 36, id: "EnterBottom"),
        ],
        [
            k("Shift", w: 2, code: 56, id: "LShift"),
            k("Z", code: 6), k("X", code: 7), k("C", code: 8), k("V", code: 9), k("B", code: 11),
            k("N", "+", code: 45), k("M", "−", code: 46),
            k(",", "End", code: 43), k(".", "PgDn", code: 47), k("/", "↓", code: 44),
            k("\\", code: 94),
            k("↑", "PgUp", code: 126),
            k("Shift", w: 1, code: 60, id: "RShift"),
        ],
        [
            k("Fn", code: nil, id: "LFn"),
            k("半/全", code: 50),
            k("⌥", code: 58, id: "LOpt"),
            k("⌘", code: 55, id: "LCmd"),
            k("英数", code: 102),
            k("", w: 3, code: 49, id: "Space"),
            k("かな", code: 104),
            k("⌘", code: 54, id: "RCmd"),
            k("⌥", code: 61, id: "ROpt"),
            k("Fn", code: nil, id: "RFn"),
            k("←", "Home", code: 123), k("↓", "PgDn", code: 125), k("→", "End", code: 124),
        ],
    ]
}()

// MARK: - DIP スイッチ（HHKB Professional HYBRID / Type-S）
// 出典: HHKB Professional HYBRID ユーザーズガイド P3PC-6641-05EN
//   SW1/SW2: OFF/OFF = HHKモード, ON/OFF = Winモード, SW2 ON = Macモード
//   SW3: ON で Delete → BS（Macモードでは無効）
//   SW4: ON で 左◇ → Fn
//   SW5: ON で ◇ と Alt を入れ替え
//   SW6: ON で 省電力無効（表示には影響しない）

enum KeyboardMode: String {
    case hhk = "HHKモード"
    case win = "Winモード"
    case mac = "Macモード"
}

struct DipSwitches: Codable, Equatable {
    var sw: [Bool] = Array(repeating: false, count: 6)   // 工場出荷時はすべて OFF

    subscript(_ n: Int) -> Bool {
        get { sw[n - 1] }
        set { sw[n - 1] = newValue }
    }

    var mode: KeyboardMode {
        if self[2] { return .mac }
        return self[1] ? .win : .hhk
    }

    /// 各スイッチが今どう効いているかの説明
    func description(of n: Int) -> String {
        switch n {
        case 1, 2: return mode.rawValue
        case 3:
            if mode == .mac { return "Macモードでは無効（Delete は BS）" }
            return self[3] ? "Delete → BS" : "Delete → Delete（前方削除）"
        case 4: return self[4] ? "左◇ → Fn" : "左◇ → ◇"
        case 5: return self[5] ? "◇ と Alt を入れ替え" : "入れ替えなし"
        case 6: return self[6] ? "省電力 無効" : "省電力 有効"
        default: return ""
        }
    }
}

/// マルチメディアキー（Fn との組み合わせ）
private let mediaFnLabels: Set<String> = ["Vol−", "Vol+", "Mute", "Eject"]

/// 配列の定義に DIP スイッチの設定を反映した行を返す
func applyDip(_ rows: [[Key]], _ dip: DipSwitches) -> [[Key]] {
    let mode = dip.mode
    return rows.map { original in
        var row = original
        for i in row.indices {
            // Fnレイヤー: マルチメディアキーは HHKモードでは使えない。Eject は Mac 向け
            if let fn = row[i].fn, mediaFnLabels.contains(fn) {
                if mode == .hhk || (mode == .win && fn == "Eject") { row[i].fn = nil }
            }

            // SW3: Delete キー（Macモードでは常に BS 扱い）
            if row[i].id == "Delete" {
                if mode == .mac {
                    row[i].keyCode = 51                 // 刻印どおりの表記のまま
                } else if dip[3] {
                    row[i].label = "BS"
                    row[i].keyCode = 51
                } else {
                    row[i].label = "Del"                // 前方削除（macOS では ⌦）
                    row[i].keyCode = 117
                }
            }
        }

        // SW5: ◇（⌘）と Alt（⌥）の機能を入れ替え
        if dip[5] {
            for i in row.indices {
                switch row[i].id {
                case "LOpt": row[i].label = "⌘"; row[i].keyCode = 55
                case "LCmd": row[i].label = "⌥"; row[i].keyCode = 58
                case "ROpt": row[i].label = "⌘"; row[i].keyCode = 54
                case "RCmd": row[i].label = "⌥"; row[i].keyCode = 61
                default: break
                }
            }
        }

        // SW4: 左◇（物理的に左側の◇の位置）を Fn にする
        if dip[4], let i = row.firstIndex(where: { $0.id == "LCmd" }) {
            row[i].label = "Fn"
            row[i].keyCode = nil
        }
        return row
    }
}

// MARK: - 状態

@MainActor
final class KeyState: ObservableObject {
    @Published var pressed: Set<UInt16> = []
    @Published var lastPressed: String = "—"
    @Published var showFnLayer = false
    @Published var showLabels = true
    @Published var layout: HHKBLayout {
        didSet { UserDefaults.standard.set(layout.rawValue, forKey: "layout") }
    }

    @Published var dip: DipSwitches {
        didSet {
            if let data = try? JSONEncoder().encode(dip) { UserDefaults.standard.set(data, forKey: "dip") }
        }
    }
    @Published var showSettings = false

    /// 配列 + DIP スイッチを反映した現在のキー配列
    var rows: [[Key]] { applyDip(layout.rows, dip) }

    init() {
        layout = HHKBLayout(rawValue: UserDefaults.standard.string(forKey: "layout") ?? "") ?? .us
        if let data = UserDefaults.standard.data(forKey: "dip"),
           let saved = try? JSONDecoder().decode(DipSwitches.self, from: data) {
            dip = saved
        } else {
            dip = DipSwitches()
        }
    }

    private var monitor: Any?
    private let modifierCodes: Set<UInt16> = [54, 55, 56, 58, 59, 60, 61, 62]

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { [weak self] event in
            guard let self else { return event }
            let code = event.keyCode
            switch event.type {
            case .keyDown:
                self.pressed.insert(code)
                let typed = event.charactersIgnoringModifiers.flatMap { _ in event.characters } ?? ""
                let base = self.label(for: code)
                self.lastPressed = (typed.count == 1 && typed != base.lowercased() && typed.unicodeScalars.allSatisfy { $0.value > 32 && $0.value < 127 })
                    ? "\(typed)  (\(base))" : base
            case .keyUp:
                self.pressed.remove(code)
            case .flagsChanged:
                if self.modifierCodes.contains(code) {
                    if self.pressed.contains(code) { self.pressed.remove(code) }
                    else { self.pressed.insert(code); self.lastPressed = self.label(for: code) }
                }
            default: break
            }
            // Esc 以外はポップオーバー内で消費（ビープ音を防ぐ）
            return code == 53 ? event : nil
        }
    }

    func label(for code: UInt16) -> String {
        for row in rows {
            if let key = row.first(where: { $0.keyCode == code }) {
                return key.id == "Space" ? "Space" : key.label
            }
        }
        return "keyCode \(code)"
    }
}

// MARK: - ビュー

struct KeyView: View {
    let key: Key
    let unit: CGFloat
    @ObservedObject var state: KeyState

    var body: some View {
        let isPad = key.id.hasPrefix("pad")
        let isPressed = key.keyCode.map { state.pressed.contains($0) } ?? false
        let text = state.showFnLayer ? (key.fn ?? "") : key.label
        // ラベル非表示モードでも、押されたキーだけは表示して答え合わせできるようにする
        let visible = state.showLabels || isPressed

        let fnColored = state.showFnLayer && key.fn != nil
        let shiftDown = state.pressed.contains(56) || state.pressed.contains(60)

        RoundedRectangle(cornerRadius: 6)
            .fill(isPad ? Color.clear : (isPressed ? Color.accentColor : Color(white: 0.22)))
            .overlay(
                Group {
                    if visible {
                        if !state.showFnLayer, let sym = key.shift {
                            // 上段: Shift 時の記号 / 下段: 通常の文字（Shift中は上段を強調）
                            VStack(spacing: 0) {
                                Text(sym)
                                    .font(.system(size: shiftDown ? 15 : 11, weight: shiftDown ? .bold : .regular))
                                    .foregroundColor(shiftDown ? .white : .white.opacity(0.6))
                                Text(key.label)
                                    .font(.system(size: shiftDown ? 11 : 15, weight: shiftDown ? .regular : .semibold))
                                    .foregroundColor(shiftDown ? .white.opacity(0.6) : .white)
                            }
                        } else {
                            Text(text)
                                .font(.system(size: text.count > 3 ? 10 : 14, weight: .medium))
                                .foregroundColor(fnColored ? .orange : .white)
                                .minimumScaleFactor(0.6)
                                .padding(2)
                        }
                    }
                }
            )
            .frame(width: key.width * unit - 4, height: unit - 4)
            .padding(2)
    }
}

struct KeyboardView: View {
    @ObservedObject var state: KeyState
    let unit: CGFloat = 42

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Blankey").font(.headline)
                Picker("配列", selection: $state.layout) {
                    ForEach(HHKBLayout.allCases) { layout in
                        Text(layout.displayName).tag(layout)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                Spacer()
                Text("最後に押したキー: \(state.lastPressed)")
                    .font(.system(.body, design: .monospaced))
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(state.rows.indices, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(state.rows[r]) { key in
                            KeyView(key: key, unit: unit, state: state)
                        }
                    }
                }
            }
            .padding(6)
            .background(Color(white: 0.12))
            .cornerRadius(8)
            // 設定画面はキーボード図と同じ場所に重ねる（ウィンドウの大きさを変えないため）
            .overlay(
                Group {
                    if state.showSettings {
                        DipSettingsView(state: state)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(white: 0.12))
                            .cornerRadius(8)
                    }
                }
            )

            HStack {
                Toggle("Fnレイヤー", isOn: $state.showFnLayer)
                Toggle("ラベル表示", isOn: $state.showLabels)
                Spacer()
                Text(state.dip.mode.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Button {
                    state.showSettings.toggle()
                } label: {
                    Image(systemName: state.showSettings ? "keyboard" : "gearshape")
                }
                .help(state.showSettings ? "キーボードに戻る" : "DIPスイッチ設定")
                Button("終了") { NSApp.terminate(nil) }
            }
            .toggleStyle(.switch)
            .controlSize(.small)

            Text("このウィンドウを開いたままキーを押すと、押したキーが光ります。")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .onAppear { state.start() }
    }
}

// MARK: - DIP スイッチ設定画面

/// 本体裏の DIP スイッチを模したトグル（上が ON）
struct DipSwitchView: View {
    let number: Int
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: 4) {
            Text("ON").font(.system(size: 9)).foregroundColor(.secondary)
            ZStack(alignment: isOn ? .top : .bottom) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(white: 0.05))
                    .frame(width: 24, height: 46)
                RoundedRectangle(cornerRadius: 3)
                    .fill(isOn ? Color.accentColor : Color(white: 0.75))
                    .frame(width: 18, height: 20)
                    .padding(3)
            }
            .frame(width: 24, height: 46)
            .contentShape(Rectangle())
            .onTapGesture { isOn.toggle() }
            .animation(.easeOut(duration: 0.12), value: isOn)
            Text("\(number)").font(.system(size: 12, weight: .semibold))
        }
    }
}

struct DipSettingsView: View {
    @ObservedObject var state: KeyState

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("DIPスイッチ（本体裏と同じ並び）").font(.subheadline.bold())
                HStack(spacing: 10) {
                    ForEach(1...6, id: \.self) { n in
                        DipSwitchView(number: n, isOn: Binding(
                            get: { state.dip[n] },
                            set: { state.dip[n] = $0 }
                        ))
                    }
                }
                .padding(10)
                .background(Color(white: 0.2))
                .cornerRadius(6)
                Button("工場出荷時に戻す（すべて OFF）") { state.dip = DipSwitches() }
                    .controlSize(.small)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("現在の設定: \(state.dip.mode.rawValue)").font(.subheadline.bold())
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 4) {
                    GridRow { Text("SW1・2").foregroundColor(.secondary); Text(state.dip.description(of: 1)) }
                    ForEach(3...6, id: \.self) { n in
                        GridRow { Text("SW\(n)").foregroundColor(.secondary); Text(state.dip.description(of: n)) }
                    }
                }
                .font(.system(size: 12))
                Text("スイッチをクリックすると切り替わります。本体のスイッチと同じにしてください。")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(14)
    }
}

// MARK: - メニューバーアイコン（オリジナル）

/// 刻印のないキーキャップを正面から見た形。
/// 外枠がキーの裾、内側の枠がキーの天面で、天面には何も描かない（= 無刻印）。
/// テンプレート画像にして、メニューバーのライト／ダークに自動で合わせる。
func makeMenuBarIcon() -> NSImage {
    let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
        NSColor.black.setStroke()

        // キーの裾（外枠）
        let skirt = NSBezierPath(roundedRect: NSRect(x: 1.75, y: 2.25, width: 14.5, height: 13.5),
                                 xRadius: 3.2, yRadius: 3.2)
        skirt.lineWidth = 1.5
        skirt.stroke()

        // キーの天面（上寄せにして立体感を出す）
        let top = NSBezierPath(roundedRect: NSRect(x: 4.5, y: 6.0, width: 9.0, height: 7.75),
                               xRadius: 1.8, yRadius: 1.8)
        top.lineWidth = 1.2
        top.stroke()

        // 天面の四隅と裾の四隅をつなぐ稜線
        let edges = NSBezierPath()
        edges.lineWidth = 1.0
        edges.lineCapStyle = .round
        for (from, to) in [(NSPoint(x: 5.0, y: 6.5), NSPoint(x: 3.0, y: 3.5)),
                           (NSPoint(x: 13.0, y: 6.5), NSPoint(x: 15.0, y: 3.5)),
                           (NSPoint(x: 5.0, y: 13.25), NSPoint(x: 3.0, y: 14.5)),
                           (NSPoint(x: 13.0, y: 13.25), NSPoint(x: 15.0, y: 14.5))] {
            edges.move(to: from)
            edges.line(to: to)
        }
        edges.stroke()
        return true
    }
    image.isTemplate = true
    image.accessibilityDescription = "Blankey"
    return image
}

// MARK: - 角丸パネル

/// 枠なしでもキー入力を受け取れるパネル
final class KeyablePanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

/// 角丸マスク用の画像（引き伸ばしても角の形が崩れない）
func roundedMask(radius: CGFloat) -> NSImage {
    let edge = radius * 2 + 1
    let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
        NSColor.black.setFill()
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
        return true
    }
    image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
    image.resizingMode = .stretch
    return image
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var panel: KeyablePanel!
    private let state = KeyState()
    private let cornerRadius: CGFloat = 22

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = makeMenuBarIcon()
            button.target = self
            button.action = #selector(togglePanel)
        }

        let hosting = NSHostingView(rootView: KeyboardView(state: state).environment(\.colorScheme, .dark))
        self.hosting = hosting
        let size = hosting.fittingSize

        // 背景のすりガラスを角丸マスクで切り抜き、その上に SwiftUI を載せる
        let effect = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        effect.material = .hudWindow
        effect.blendingMode = .behindWindow
        effect.state = .active
        effect.maskImage = roundedMask(radius: cornerRadius)
        hosting.frame = effect.bounds
        hosting.autoresizingMask = [.width, .height]
        effect.addSubview(hosting)

        panel = KeyablePanel(contentRect: effect.frame,
                             styleMask: [.borderless, .nonactivatingPanel],
                             backing: .buffered, defer: false)
        panel.contentView = effect
        // システムがライトモードでも、ボタン類を暗い背景に合う見た目にする
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false

        // パネルの外をクリックしたら閉じる
        NotificationCenter.default.addObserver(forName: NSWindow.didResignKeyNotification,
                                               object: panel, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, !self.keepOpen else { return }
                self.panel.orderOut(nil)
            }
        }

        // 配列を切り替えたら、ウィンドウの大きさを合わせ直す
        layoutObserver = state.$layout
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                DispatchQueue.main.async { self?.fitPanelToContent() }
            }

        // 確認・スクリーンショット用の起動オプション
        //   --show      起動時にウィンドウを開き、フォーカスが外れても閉じない
        //   --settings  DIPスイッチ設定画面を開いた状態にする
        //   --snapshot <ディレクトリ>  画面を PNG で書き出して終了（README 用）
        let args = CommandLine.arguments
        if args.contains("--settings") { state.showSettings = true }
        if args.contains("--snapshot") {
            keepOpen = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.togglePanel()
                self?.snapshotIfRequested()
            }
        }
        if args.contains("--show") {
            keepOpen = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.togglePanel()
            }
        }
    }

    private var keepOpen = false
    private var hosting: NSView?
    private var layoutObserver: AnyCancellable?

    /// 中身の大きさに合わせてパネルを伸縮する（上端の位置は固定）
    private func fitPanelToContent() {
        guard let hosting, let panel else { return }
        hosting.layoutSubtreeIfNeeded()
        let size = hosting.fittingSize
        guard size != panel.frame.size else { return }
        var frame = panel.frame
        frame.origin.y += frame.height - size.height
        frame.size = size
        if let screen = panel.screen ?? NSScreen.main {
            let visible = screen.visibleFrame
            frame.origin.x = min(max(frame.origin.x, visible.minX + 8), visible.maxX - size.width - 8)
        }
        panel.setFrame(frame, display: true)
        panel.invalidateShadow()
    }

    // MARK: スクリーンショット書き出し（README 用）
    //   --snapshot <ディレクトリ>  キーボード画面と設定画面を PNG で保存して終了する

    private func snapshotIfRequested() {
        let args = CommandLine.arguments
        guard let i = args.firstIndex(of: "--snapshot"), i + 1 < args.count else { return }
        let dir = URL(fileURLWithPath: args[i + 1], isDirectory: true)
        state.showSettings = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self else { return }
            self.saveSnapshot(to: dir.appendingPathComponent("keyboard.png"))
            self.state.showSettings = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.saveSnapshot(to: dir.appendingPathComponent("settings.png"))
                NSApp.terminate(nil)
            }
        }
    }

    /// 自分のパネルを撮影して PNG で保存する（自アプリのウィンドウなので画面収録の権限は不要）
    private func saveSnapshot(to url: URL) {
        panel.displayIfNeeded()
        guard let image = CGWindowListCreateImage(.null, .optionIncludingWindow,
                                                  CGWindowID(panel.windowNumber),
                                                  [.boundsIgnoreFraming, .bestResolution]) else { return }
        let rep = NSBitmapImageRep(cgImage: image)
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
    }

    @objc private func togglePanel() {
        if panel.isVisible {
            panel.orderOut(nil)
            return
        }
        // メニューバーのアイコンの真下に配置
        if let button = statusItem.button, let win = button.window {
            let iconFrame = win.convertToScreen(button.convert(button.bounds, to: nil))
            let size = panel.frame.size
            var x = iconFrame.midX - size.width / 2
            if let screen = win.screen {
                x = min(max(x, screen.visibleFrame.minX + 8), screen.visibleFrame.maxX - size.width - 8)
            }
            panel.setFrameOrigin(NSPoint(x: x, y: iconFrame.minY - size.height - 6))
        }
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        panel.invalidateShadow()
    }
}

// MARK: - アプリ

@main
struct BlankeyMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
