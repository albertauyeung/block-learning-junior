import SwiftUI

enum Screen: String { case home, lesson, test, whack, match, stories, words, stickers, parent }

/// 學字樂園（中文字）呢個小 app 嘅畫面切換
struct HanziRootView: View {
    var onExit: () -> Void          // 返大廳
    @State private var screen: Screen = AppConfig.demoScreen

    var body: some View {
        Group {
            switch screen {
            case .home: HomeView(go: go, onExit: onExit).transition(.opacity)
            case .lesson: LessonView(onHome: home, demo: AppConfig.demo).transition(.opacity)
            case .test: TestView(onHome: home, demo: AppConfig.demo).transition(.opacity)
            case .whack: WhackView(onHome: home, demo: AppConfig.demo).transition(.opacity)
            case .match: MatchView(onHome: home, demo: AppConfig.demo).transition(.opacity)
            case .stories: StoriesView(onHome: home, demo: AppConfig.demo).transition(.opacity)
            case .words: WordsView(onHome: home).transition(.opacity)
            case .stickers: StickersView(onHome: home).transition(.opacity)
            case .parent: ParentView(onHome: home).transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func go(_ s: Screen) {
        withAnimation(.easeInOut(duration: 0.2)) { screen = s }
    }

    private func home() {
        Sound.shared.tap()
        go(.home)
    }
}
