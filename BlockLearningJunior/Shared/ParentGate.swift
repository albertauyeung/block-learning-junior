import SwiftUI

/// 家長先入到嘅掣：要長按 1.5 秒，小朋友唔會誤撳
struct ParentGate: View {
    @Environment(\.unit) private var u
    var action: () -> Void
    @State private var holding = false
    @State private var showHint = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 1 * u) {
            if showHint {
                Text("家長請長按 ⚙️")
                    .font(.block(2.4 * u))
                    .foregroundStyle(Palette.ink)
                    .padding(1.4 * u)
                    .background(BlockFace(color: Palette.card, gui: true))
                    .transition(.opacity)
            }
            Text("⚙️")
                .font(.system(size: 4.4 * u))
                .frame(width: 9 * u, height: 9 * u)
                .background(BlockFace(color: Palette.stone, pressed: holding))
                .overlay(alignment: .bottom) {
                    // 長按進度
                    Rectangle()
                        .fill(Palette.xp)
                        .frame(width: holding ? 9 * u - 8 : 0, height: 0.9 * u)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(4)
                        .animation(holding ? .linear(duration: 1.5) : .easeOut(duration: 0.15), value: holding)
                }
                .onLongPressGesture(minimumDuration: 1.5, maximumDistance: 60) {
                    holding = false
                    Sound.shared.pop()
                    action()
                } onPressingChanged: { pressing in
                    if !pressing && holding {
                        // 撳得太快：提示要長按
                        withAnimation { showHint = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { withAnimation { showHint = false } }
                    }
                    holding = pressing
                }
                .accessibilityLabel("家長設定（長按）")
        }
        .padding(3 * u)
    }
}
