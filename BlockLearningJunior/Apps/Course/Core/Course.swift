import SwiftUI

/// 一門「認字」課程：字庫 + 用字。學習邏輯（Engine）同畫面（Apps/Course/UI）係共用嘅。
struct Course: Identifiable {
    let id: String
    let title: String           // 主頁大字
    let subtitle: String
    let verb: String            // 「開始＿＿」
    let char: String            // 單個嘅叫乜（字／假名）
    let word: String            // 多個砌埋嘅叫乜（詞語／生字）
    let curriculum: Curriculum
    let stories: [Story]        // 冇故事書就係空
    let storage: String         // 部機儲存用嘅 key 開頭
    let cloudField: String      // Firestore users/{uid} 入面邊一欄

    func unit(_ item: Item) -> String { item.isWord ? word : char }

    /// 學字樂園：key 同雲端欄位沿用舊 app 嘅，舊進度先讀得返
    static let hanzi = Course(id: "hanzi", title: "學字樂園", subtitle: "一齊嚟學中文字！", verb: "學字", char: "字", word: "詞語",
                              curriculum: .shared, stories: Library.stories, storage: "jcl", cloudField: "json")

    static let japanese = Course(id: "japanese", title: "日文樂園", subtitle: "一齊嚟學日文！", verb: "學日文", char: "假名", word: "生字",
                                 curriculum: .japanese, stories: [], storage: "blj-ja", cloudField: "ja")
}

private struct CourseKey: EnvironmentKey {
    static let defaultValue = Course.hanzi
}

extension EnvironmentValues {
    /// 而家喺邊門課程入面（由 CourseRootView 設定）
    var course: Course {
        get { self[CourseKey.self] }
        set { self[CourseKey.self] = newValue }
    }
}

/// 所有課程嘅進度
@MainActor
final class Stores: ObservableObject {
    let hanzi: Store
    let japanese: Store
    var all: [Store] { [hanzi, japanese] }

    init(cloud: Cloud, defaults: UserDefaults, demo: Bool) {
        hanzi = Store(course: .hanzi, cloud: cloud, defaults: defaults, demo: demo ? AppConfig.demoProgress(Course.hanzi.curriculum) : nil)
        japanese = Store(course: .japanese, cloud: cloud, defaults: defaults, demo: demo ? AppConfig.demoProgress(Course.japanese.curriculum) : nil)
    }

    func store(for id: String) -> Store? { all.first { $0.course.id == id } }

    func syncAll() async {
        for s in all { await s.syncNow() }
    }
}
