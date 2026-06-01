// タスク追加フォームの状態管理。
// View（TaskPopoverView）から呼ばれる submit() / loadDatabase() を提供する。

import Foundation
import SwiftUI
import Combine

@MainActor
final class TaskFormViewModel: ObservableObject {
    // MARK: フォーム入力

    @Published var title: String = ""
    @Published var dueDate: Date = Date()
    @Published var selectedStatusId: String? = nil

    // MARK: ロード済みデータ

    @Published var statuses: [NotionStatusOption] = []
    @Published var hasLoadedDatabase: Bool = false

    // MARK: UI 状態

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var toastMessage: String? = nil

    // MARK: 依存

    private var settings: SettingsStore { SettingsStore.shared }
    private var notionClient: NotionClient { NotionClient.shared }

    // MARK: - 公開メソッド

    /// データベーススキーマを取得し、ステータスの選択肢をロードする。
    func loadDatabase() async {
        guard settings.isConfigured else { return }

        do {
            let db = try await notionClient.fetchDatabase(id: settings.databaseId)
            if let prop = db.properties["ステータス"],
               case .status(let info) = prop {
                self.statuses = info.options
            }
            self.hasLoadedDatabase = true
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    /// 入力内容を Notion に送信する。
    /// - Returns: 成功した場合 true（呼び出し側でポップオーバーを閉じる）。
    func submit() async -> Bool {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return false }

        guard settings.isConfigured else {
            errorMessage = "Token / Database ID が未設定です"
            return false
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await notionClient.createTask(
                databaseId: settings.databaseId,
                title: title,
                dueDate: dueDate,
                statusName: selectedStatusName
            )
            // 成功 → フォームリセット
            resetForm()
            toastMessage = "追加しました"
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// 選択中のステータス ID に対応する name（送信に使う）
    var selectedStatusName: String? {
        guard let id = selectedStatusId else { return nil }
        return statuses.first { $0.id == id }?.name
    }

    // MARK: - 内部

    private func resetForm() {
        title = ""
        dueDate = Date()
        selectedStatusId = nil
    }
}
