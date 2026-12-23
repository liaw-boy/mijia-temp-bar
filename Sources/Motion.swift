import AppKit

/// 面板內容改變時的淡入淡出。畫面底下立刻就是最終內容，動畫只蓋在上面：
/// 中途再切換會直接換成新的過場，不擋點擊，也不會停在半路；由系統合成，App 不用逐格重畫。
enum Motion {
    /// 面板沒開著或使用者開了「減少動態效果」就不動 (測試可替換)
    static var isAllowed: (NSView) -> Bool = { $0.window?.isVisible == true && !reduceMotion }
    static var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    static func fade(_ view: NSView) {
        guard isAllowed(view) else { return }
        view.wantsLayer = true
        let transition = CATransition()
        transition.type = .fade
        transition.duration = 0.2
        view.layer?.add(transition, forKey: kCATransition)
    }
}
