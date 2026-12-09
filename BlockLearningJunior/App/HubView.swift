import SwiftUI

/// 大廳：揀今日學邊一門課程
struct HubView: View {
    @EnvironmentObject private var stores: Stores
    @Environment(\.unit) private var u
    var open: (MiniApp) -> Void
    var onSettings: () -> Void

    var body: some View {
        VStack(spacing: 3 * u) {
            Spacer(minLength: 0)
            VStack(spacing: 1 * u) {
                TitleText(text: AppConfig.name, size: 10 * u)
                Text("今日想學乜嘢？")
                    .font(.block(3.6 * u))
                    .foregroundStyle(.white)
                    .hardShadow()
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 32 * u), spacing: 3 * u)], spacing: 3 * u) {
                ForEach(MiniApps.all) { app in
                    Button {
                        Sound.shared.pop()
                        open(app)
                    } label: {
                        if let store = stores.store(for: app.id) {
                            // 進度一變（例如同步返嚟）就更新
                            CourseStatus(store: store) { tile(icon: app.icon, color: Color(hex: app.color), title: app.title, line: app.tagline, status: $0) }
                        } else {
                            tile(icon: app.icon, color: Color(hex: app.color), title: app.title, line: app.tagline, status: nil)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(app.title)
                }
                // 之後加新課程就會喺度出現
                tile(icon: "🔒", color: Palette.stone, title: "更多課程", line: "快將推出", status: nil)
                    .opacity(0.7)
                    .accessibilityLabel("更多課程快將推出")
            }
            .frame(maxWidth: 76 * u)
            Spacer(minLength: 0)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4 * u)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomTrailing) { ParentGate(action: onSettings) }
    }

    private func tile(icon: String, color: Color, title: String, line: String, status: String?) -> some View {
        VStack(spacing: 1.4 * u) {
            Text(icon)
                .font(.learn(13 * u))
                .foregroundStyle(.white)
                .hardShadow()
                .frame(width: 22 * u, height: 22 * u)
                .background(BlockFace(color: color))
            Text(title)
                .font(.block(4 * u))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(line)
                .font(.block(2.6 * u))
                .foregroundStyle(Palette.muted)
            Text(status ?? " ")
                .font(.block(2.2 * u))
                .foregroundStyle(Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(2.4 * u)
        .frame(maxWidth: .infinity)
        .background(BlockFace(color: Palette.card, gui: true))
    }
}

/// 睇住一門課程嘅進度，俾大廳嗰格顯示
private struct CourseStatus<Content: View>: View {
    @ObservedObject var store: Store
    @ViewBuilder var content: (String) -> Content

    var body: some View {
        let total = store.curriculum.levels.count
        let lv = store.currentLevel
        let n = store.learned.count
        content(lv >= total ? "全部過晒關 🏆" : n == 0 ? "未開始" : "第 \(lv + 1) 關 · 識 \(n) 個")
    }
}
