import SwiftUI

/// 大廳入面嘅一個小 app（一門課程）。
/// 加新課程：喺 Apps/ 開一個資料夾放佢自己嘅邏輯同畫面，喺 MiniApps.all 加一項，
/// 再喺 RootView.content(_:) 同 HubView.status(for:) 各加一個 case。
struct MiniApp: Identifiable, Equatable {
    let id: String
    let title: String          // 大廳顯示嘅名
    let tagline: String        // 一句講學乜
    let icon: String           // 圖示上面嘅字或者 emoji
    let color: UInt32          // 圖示方塊嘅顏色
}

enum MiniApps {
    static let hanzi = MiniApp(id: "hanzi", title: "學字樂園", tagline: "學中文字", icon: "字", color: 0x5D9B3A)

    static let all: [MiniApp] = [hanzi]
}
