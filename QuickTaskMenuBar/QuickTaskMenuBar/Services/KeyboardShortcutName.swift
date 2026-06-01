// グローバルホットキーの名前と既定値の定義。
// KeyboardShortcuts ライブラリ（sindresorhus/KeyboardShortcuts）を使用。

import AppKit
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    /// メニューバーポップオーバーをトグルするホットキー（既定: ⌘⇧T）
    static let toggleQuickTask = Self(
        "toggleQuickTask",
        default: .init(.t, modifiers: [.command, .shift])
    )
}
