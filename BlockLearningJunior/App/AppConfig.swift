import SwiftUI

/// 開 app 嘅參數。`-demo <畫面>` 係俾自動截圖用：唔使登入，用示範進度。
enum AppConfig {
    /// 成個 app 嘅中文名（大廳同登入畫面用）
    static let name = "方塊學園"

    /// `-demo` 後面嗰個字，原樣（例如 "home"、"ja-quiz"）
    private static let rawDemo: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-demo"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()

    /// 示範邊個畫面。前面加 `ja-`（例如 `-demo ja-quiz`）就係睇日文樂園嗰個畫面
    static let demo: String? = rawDemo.map { $0.hasPrefix("ja-") ? String($0.dropFirst(3)) : $0 }

    static let landscape = ProcessInfo.processInfo.arguments.contains("-landscape")

    /// 示範模式直接入邊個小 app（nil = 留喺大廳）
    static var demoApp: MiniApp? {
        switch demo {
        case nil, "hub", "gate", "settings": return nil
        default: return rawDemo?.hasPrefix("ja-") == true ? MiniApps.japanese : MiniApps.hanzi
        }
    }

    static var demoScreen: Screen {
        switch demo {
        case "intro", "quiz", "picture", "sentence", "reward": return .lesson
        case "testpic", "testresult": return .test
        case "story", "storyend": return .stories
        case let s?: return Screen(rawValue: s) ?? .home
        case nil: return .home
        }
    }

    /// 示範進度：學到第 3 關中間
    static func demoProgress(_ cur: Curriculum) -> Progress {
        var p = Progress()
        let now = Engine.nowMs()
        Engine.skip(toLevel: 2, &p, cur, now: now)
        for (i, item) in cur.items.filter({ $0.lv == 2 }).prefix(9).enumerated() {
            p.cards[item.c] = Card(box: i % 6, due: now + (i % 3 == 0 ? -1 : Engine.day), right: i, wrong: i % 2, added: now - 3 * Engine.day, lastSeen: now - 2 * 60 * 60 * 1000)
        }
        for s in cur.pages[2].s.prefix(7) { p.album[s] = 1 }
        for s in cur.sentences.prefix(3) { p.read[s.t] = 1 }
        p.sessions = 41
        var t = TestStats()
        t.taken = 6; t.gems = 47; t.gold = 1; t.silver = 3; t.bronze = 1; t.best = 10
        p.test = t
        return p
    }
}
