import SwiftUI

/// 大廳嘅家長設定：成個 app 共用嘅嘢（讀音、帳戶）。每門課程自己嘅進度喺嗰門課程入面睇。
struct SettingsView: View {
    @EnvironmentObject private var stores: Stores
    @EnvironmentObject private var cloud: Cloud
    @Environment(\.unit) private var u
    var onClose: () -> Void

    @State private var confirmSignOut = false
    @State private var sync = SyncState()

    private struct SyncState {
        var message: String?
        var syncing = false
        var last: Date?
    }

    /// 所有課程嘅同步狀態合埋睇
    private func refresh() {
        sync = SyncState(message: stores.all.compactMap(\.syncMessage).first,
                         syncing: stores.all.contains { $0.syncing },
                         last: stores.all.compactMap(\.lastSync).max())
    }

    var body: some View {
        VStack(spacing: 1.5 * u) {
            TopBar(onHome: {
                Sound.shared.tap()
                onClose()
            }) { TitleText(text: "家長設定", size: 5 * u) }
            ScrollView {
                VStack(spacing: 2.4 * u) {
                    voicePanel
                    accountPanel
                    Panel {
                        VStack(alignment: .leading, spacing: 1.6 * u) {
                            heading("ℹ️ 關於")
                            para("每門課程嘅學習進度同工具，入咗嗰門課程之後長按 ⚙️ 就見到。")
                            para("學字用嘅字體：芫荽 Iansui（SIL Open Font License）。").opacity(0.7)
                        }
                    }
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
            Sound.shared.pickVoice()
            refresh()
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in refresh() }
        .alert("登出？", isPresented: $confirmSignOut) {
            Button("登出", role: .destructive) {
                Task { @MainActor in
                    await stores.syncAll()
                    stores.all.forEach { $0.cancelPendingSync() }
                    cloud.signOut()
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("登出之後要再登入先用得返個 app。進度已經儲咗喺雲端。")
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

    private var voicePanel: some View {
        Panel {
            VStack(alignment: .leading, spacing: 1.6 * u) {
                heading("🔊 讀音")
                if let v = Sound.shared.voiceDescription {
                    para("廣東話用緊：\(v)")
                } else {
                    para("⚠️ 搵唔到廣東話聲。請去「設定 → 輔助使用 → 朗讀內容 → 聲音 → 中文（香港）」下載。")
                }
                if let v = Sound.shared.japaneseVoiceDescription {
                    para("日文用緊：\(v)")
                } else {
                    para("⚠️ 搵唔到日文聲。請喺同一度揀「日文」下載。")
                }
                para("想把聲自然啲，可以喺上面嗰度下載「增強版」或者「高級版」。")
                HStack(spacing: 1.6 * u) {
                    Button("試吓廣東話") { Sound.shared.speak("你好！我哋一齊學中文字啦！") }
                        .buttonStyle(BlockButtonStyle(color: Palette.water, size: 2.8))
                    Button("試吓日文") { Sound.shared.speak("こんにちは") }
                        .buttonStyle(BlockButtonStyle(color: Palette.water, size: 2.8))
                }
            }
        }
    }

    private var accountPanel: some View {
        Panel {
            VStack(alignment: .leading, spacing: 1.6 * u) {
                heading("☁️ 帳戶")
                if let account = cloud.account {
                    para("已登入：\(account.email)")
                    if let msg = sync.message {
                        para("⚠️ \(msg)")
                    } else if sync.syncing {
                        para("同步緊…")
                    } else if let t = sync.last {
                        para("上次同步：\(t.formatted(date: .omitted, time: .shortened))")
                    }
                    HStack(spacing: 1.6 * u) {
                        Button("即刻同步") { Task { @MainActor in await stores.syncAll(); refresh() } }
                            .buttonStyle(BlockButtonStyle(color: Palette.water, size: 2.8))
                            .disabled(sync.syncing)
                        Button("登出") { confirmSignOut = true }
                            .buttonStyle(BlockButtonStyle(color: Palette.red, size: 2.8))
                    }
                } else {
                    para("未登入（示範模式）。")
                }
            }
        }
    }
}
