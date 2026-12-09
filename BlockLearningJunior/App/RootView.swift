import SwiftUI

/// 成個 app 嘅外殼：登入閘 → 大廳 → 揀咗嘅小 app
struct RootView: View {
    @EnvironmentObject private var stores: Stores
    @EnvironmentObject private var cloud: Cloud
    @Environment(\.scenePhase) private var phase
    @State private var current: MiniApp? = AppConfig.demoApp
    @State private var settings = AppConfig.demo == "settings"

    /// 登入咗先過到閘（示範模式除外）
    private var unlocked: Bool { AppConfig.demo != nil && AppConfig.demo != "gate" || cloud.account != nil }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                WorldBackground()
                Group {
                    if !unlocked {
                        GateView().transition(.opacity)
                    } else if settings {
                        SettingsView(onClose: { show(nil, settings: false) }).transition(.opacity)
                    } else if let app = current {
                        content(app).transition(.opacity)
                    } else {
                        HubView(open: { show($0, settings: false) }, onSettings: { show(nil, settings: true) })
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .environment(\.unit, min(geo.size.width, geo.size.height) / 100 * (geo.size.width < geo.size.height ? 1.25 : 1))
        }
        .preferredColorScheme(.light)
        .onAppear {
            // 截圖用：打橫
            if AppConfig.landscape {
                let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
                scene?.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight))
            }
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        // 登入咗、或者返嚟個 app：攞最新進度
        .onChange(of: cloud.account) { _, account in
            if account != nil { Task { await stores.syncAll() } } else { show(nil, settings: false) }
        }
        .onChange(of: phase) { _, new in
            if new == .active || new == .background { Task { await stores.syncAll() } }
        }
    }

    /// 每個小 app 嘅入口。
    @ViewBuilder
    private func content(_ app: MiniApp) -> some View {
        if let store = stores.store(for: app.id) {
            // 「認字」課程：共用同一套畫面，換咗字庫同進度
            CourseRootView(onExit: {
                Sound.shared.tap()
                Sound.shared.stopSpeaking()
                show(nil, settings: false)
            })
            .environmentObject(store)
            .environment(\.course, store.course)
            .id(app.id)
        } else {
            HubView(open: { show($0, settings: false) }, onSettings: { show(nil, settings: true) })
        }
    }

    private func show(_ app: MiniApp?, settings: Bool) {
        withAnimation(.easeInOut(duration: 0.2)) {
            current = app
            self.settings = settings
        }
    }
}
