import SwiftUI

/// 一門課程嘅家長頁：學習進度、跳關、清除（讀音同帳戶喺大廳嘅家長設定）
struct ParentView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.unit) private var u
    var onHome: () -> Void

    @State private var skipTo = 1
    @State private var confirmSkip = false
    @State private var confirmReset = false
    @State private var notice: String?

    var body: some View {
        VStack(spacing: 1.5 * u) {
            TopBar(onHome: onHome) { TitleText(text: "學習進度", size: 5 * u) }
            ScrollView {
                VStack(spacing: 2.4 * u) {
                    progressPanel
                    toolsPanel
                }
                .frame(maxWidth: 90 * u)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 2 * u)
            }
            .scrollIndicators(.hidden)
        }
        .padding(.horizontal, 3 * u)
        .padding(.top, 2 * u)
        .padding(.bottom, WorldBackground.ground * u)
        .onAppear {
            skipTo = min(max(store.currentLevel + 1, 1), store.curriculum.levels.count - 1)
        }
        .alert("由第 \(skipTo + 1) 關開始？", isPresented: $confirmSkip) {
            Button("確定") {
                store.update { Engine.skip(toLevel: skipTo, &$0, store.curriculum) }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("第 1 至 \(skipTo) 關有 \(Engine.unlearnedCount(before: skipTo, store.progress, store.curriculum)) 個字／詞語未學，會當做學過，之後三個禮拜分批溫返。")
        }
        .alert("清除所有進度？", isPresented: $confirmReset) {
            Button("清除", role: .destructive) { store.update { Engine.reset(&$0) } }
            Button("取消", role: .cancel) {}
        } message: {
            Text("學習進度同貼紙都會清除，雲端同其他裝置都會一齊清。")
        }
        .alert("提示", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("好") {}
        } message: {
            Text(notice ?? "")
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(.block(3.4 * u)).foregroundStyle(Palette.ink).frame(maxWidth: .infinity, alignment: .leading)
    }

    private func para(_ text: String) -> some View {
        Text(text).font(.system(size: 2.6 * u, weight: .medium)).foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var progressPanel: some View {
        let cur = store.curriculum, p = store.progress
        let learned = store.learned
        let nw = learned.filter(\.isWord).count
        let allWords = cur.items.filter(\.isWord).count
        let strong = learned.filter { (p.cards[$0.c]?.box ?? 0) >= 4 }.count
        let readCount = cur.sentences.filter { (p.read[$0.t] ?? 0) > 0 }.count
        let lv = store.currentLevel
        let now = Engine.nowMs()
        return Panel {
            VStack(alignment: .leading, spacing: 1.6 * u) {
                heading("📊 學習進度")
                para("學咗 \(learned.count - nw) / \(cur.items.count - allWords) 個字、\(nw) / \(allWords) 個詞語，熟練 \(strong) 個，識讀 \(readCount) / \(cur.sentences.count) 句句子，上咗 \(p.sessions) 堂。")
                para(lv < cur.levels.count ? "而家喺第 \(lv + 1) / \(cur.levels.count) 關（\(cur.levels[lv].name)）。" : "全部關都過晒 🏆")
                if let t = p.test, t.taken > 0 {
                    para("小測驗玩咗 \(t.taken) 次，最高 \(t.best) / \(Engine.testSize) 分；🥇 \(t.gold)　🥈 \(t.silver)　🥉 \(t.bronze)　鑽石 \(t.gems) 粒。")
                }
                if !learned.isEmpty {
                    LazyVStack(spacing: 0) {
                        row(["字", "程度", "答啱", "答錯", "下次溫"], header: true)
                        ForEach(learned) { item in
                            if let c = p.cards[item.c] {
                                row([item.c, "\(c.box)/5", "\(c.right)", "\(c.wrong)", Self.dueText(c.due, now: now)], header: false)
                            }
                        }
                    }
                }
            }
        }
    }

    private func row(_ cells: [String], header: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(cells.indices, id: \.self) { i in
                    Text(cells[i])
                        .font(i == 0 && !header ? .learn(4.4 * u) : .system(size: 2.5 * u, weight: header ? .bold : .regular))
                        .foregroundStyle(header ? Palette.muted : Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 0.8 * u)
            Rectangle().fill(Palette.stone.opacity(0.6)).frame(height: 1)
        }
    }

    private static func dueText(_ due: Int, now: Int) -> String {
        if due <= now { return "今日" }
        let d = Date(timeIntervalSince1970: Double(due) / 1000)
        let c = Calendar.current.dateComponents([.day, .month], from: d)
        return "\(c.day ?? 0)/\(c.month ?? 0)"
    }

    private var toolsPanel: some View {
        let levels = store.curriculum.levels
        return Panel {
            VStack(alignment: .leading, spacing: 1.6 * u) {
                heading("⚙️ 其他")
                para("喺第二度學過？由呢關開始，之前嘅關當學過（已有嘅進度唔會少）：")
                HStack(spacing: 1.6 * u) {
                    Picker("由邊關開始", selection: $skipTo) {
                        ForEach(1..<max(levels.count, 2), id: \.self) { i in
                            Text("第 \(i + 1) 關：\(levels[min(i, levels.count - 1)].name)").tag(i)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Palette.ink)
                    .padding(.horizontal, 1 * u)
                    .background(BlockFace(color: .white, gui: true, border: 3))
                    Button("由呢關開始") {
                        if Engine.unlearnedCount(before: skipTo, store.progress, store.curriculum) == 0 {
                            notice = "第 \(skipTo + 1) 關之前嘅字已經學晒喇。"
                        } else {
                            confirmSkip = true
                        }
                    }
                    .buttonStyle(BlockButtonStyle(color: Palette.grass, size: 2.8))
                }
                Button("清除所有進度") { confirmReset = true }
                    .buttonStyle(BlockButtonStyle(color: Palette.red, size: 2.8))
                    .padding(.top, 2 * u)
            }
        }
    }
}
