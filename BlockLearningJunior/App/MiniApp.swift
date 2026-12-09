import SwiftUI

/// 大廳入面嘅一個小 app（一門課程）。
/// 加新嘅「認字」課程（好似中文字、日文假名）：喺 Course.swift 加一個 Course、Stores 加一個 Store，喺 MiniApps.all 加一項（id 同 Course 一樣）。
/// 加其他玩法嘅小 app：喺 Apps/ 開資料夾放自己嘅畫面，再喺 RootView.content(_:) 加一個 case。
struct MiniApp: Identifiable, Equatable {
    let id: String
    let title: String          // 大廳顯示嘅名
    let tagline: String        // 一句講學乜
    let icon: String           // 圖示上面嘅字或者 emoji
    let color: UInt32          // 圖示方塊嘅顏色
}

enum MiniApps {
    static let hanzi = MiniApp(id: "hanzi", title: "學字樂園", tagline: "學中文字", icon: "字", color: 0x5D9B3A)

    static let japanese = MiniApp(id: "japanese", title: "日文樂園", tagline: "學日文假名", icon: "あ", color: 0xC8553D)

    static let all: [MiniApp] = [hanzi, japanese]
}
