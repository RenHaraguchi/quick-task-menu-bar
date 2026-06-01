// macOS ログイン時の自動起動制御。
// SMAppService.mainApp を使ってログイン項目として登録／解除する。
// 注意: /Applications 配下に配置されているアプリでないと正しく動作しない。

import Foundation
import ServiceManagement
import Combine

@MainActor
final class LaunchAtLoginService: ObservableObject {
    static let shared = LaunchAtLoginService()

    /// 現在の自動起動有効状態
    @Published private(set) var isEnabled: Bool

    /// 最後の操作で発生したエラーメッセージ（nil なら成功）
    @Published var lastError: String?

    private init() {
        self.isEnabled = (SMAppService.mainApp.status == .enabled)
    }

    /// 現在の状態を OS から再取得する。
    func refresh() {
        isEnabled = (SMAppService.mainApp.status == .enabled)
    }

    /// 自動起動を有効化する。
    func enable() {
        do {
            try SMAppService.mainApp.register()
            isEnabled = true
            lastError = nil
        } catch {
            lastError = "自動起動の有効化に失敗: \(error.localizedDescription)"
            // 状態を OS から再取得
            refresh()
        }
    }

    /// 自動起動を無効化する。
    func disable() {
        do {
            try SMAppService.mainApp.unregister()
            isEnabled = false
            lastError = nil
        } catch {
            lastError = "自動起動の無効化に失敗: \(error.localizedDescription)"
            refresh()
        }
    }
}
