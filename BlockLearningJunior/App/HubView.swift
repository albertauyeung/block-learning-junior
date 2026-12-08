import SwiftUI

/// 大廳：揀今日學邊一門課程
struct HubView: View {
    @EnvironmentObject private var store: Store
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
                        tile(icon: app.icon, color: Color(hex: app.color), title: app.title, line: app.tagline, status: status(for: app))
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

    /// 每門課程喺大廳顯示嘅一行進度
    private func status(for app: MiniApp) -> String? {
        switch app.id {
        case MiniApps.hanzi.id:
            let total = store.curriculum.levels.count
            let lv = store.currentLevel
            return lv < total ? "第 \(lv + 1) 關 · 識 \(store.learned.count) 個字詞" : "全部過晒關 🏆"
        default:
            return nil
        }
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
