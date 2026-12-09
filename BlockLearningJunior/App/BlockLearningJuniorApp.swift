import SwiftUI

@main
struct BlockLearningJuniorApp: App {
    @StateObject private var cloud: Cloud
    @StateObject private var stores: Stores

    init() {
        let cloud = Cloud()
        let demo = AppConfig.demo != nil
        // 示範模式用另一個儲存位，唔會掂到真嘅進度
        let defaults = demo ? (UserDefaults(suiteName: "demo") ?? .standard) : .standard
        _cloud = StateObject(wrappedValue: cloud)
        _stores = StateObject(wrappedValue: Stores(cloud: cloud, defaults: defaults, demo: demo))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(stores)
                .environmentObject(cloud)
                .onOpenURL { cloud.handle($0) }
        }
    }
}
