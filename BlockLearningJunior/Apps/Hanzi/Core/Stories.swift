import Foundation

/// 場景入面嘅一幅像素圖：n = 圖名，x = 左邊位置，b = 腳底嗰行，f = 1 就左右反轉
struct ScenePiece: Hashable, Decodable {
    let n: String
    let x: Int
    let b: Int
    let f: Int
}

/// 故事書嘅一頁：一句句子 + 一幅場景
struct StoryPage: Hashable, Decodable {
    let t: String
    let bg: String            // day / night / room / rain
    let s: [ScenePiece]
}

/// 一本故事書。lv = 要學晒頭幾多關先睇得（入面嘅字全部喺嗰啲關學過）
struct Story: Hashable, Identifiable, Decodable {
    let id: String
    let lv: Int
    let title: String
    let pages: [StoryPage]
}

/// 故事書：由 Resources/stories.json 讀入
enum Library {
    static let stories: [Story] = {
        guard let url = Bundle.main.url(forResource: "stories", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Story].self, from: data) else {
            fatalError("stories.json 讀唔到")
        }
        return list.sorted { $0.lv < $1.lv }
    }()
}
