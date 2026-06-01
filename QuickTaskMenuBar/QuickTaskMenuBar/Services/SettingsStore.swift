// アプリ設定（Token / Database ID）の保持。
// Token は Keychain に、Database ID は UserDefaults に保存する。

import Foundation
import Combine

@MainActor
final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    @Published var token: String
    @Published var databaseId: String

    private static let databaseIdKey = "databaseId"

    private init() {
        self.token = KeychainStore.shared.getToken() ?? ""
        self.databaseId =
            UserDefaults.standard.string(forKey: Self.databaseIdKey) ?? ""
    }

    /// 入力された Token / Database ID を永続化する。
    func save() {
        KeychainStore.shared.setToken(token)
        UserDefaults.standard.set(databaseId, forKey: Self.databaseIdKey)
    }

    /// Token / DB ID が両方設定済みか
    var isConfigured: Bool {
        !token.isEmpty && !databaseId.isEmpty
    }
}
