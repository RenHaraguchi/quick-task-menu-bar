// 初回または更新時の設定画面。
// Notion Integration Token と Database ID を入力して保存する。

import SwiftUI
import KeyboardShortcuts

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var settings = SettingsStore.shared
    @StateObject private var launchService = LaunchAtLoginService.shared

    @State private var tokenInput: String = ""
    @State private var databaseIdInput: String = ""
    @State private var savedMessage: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("設定")
                .font(.title2.bold())

            // Token 入力
            VStack(alignment: .leading, spacing: 6) {
                Text("Notion Integration Token")
                    .font(.system(size: 12, weight: .medium))
                SecureField("ntn_xxxxxxxxxxxxxxxxxxxxxxxx", text: $tokenInput)
                    .textFieldStyle(.roundedBorder)
                Text("https://www.notion.so/my-integrations で取得して、対象 DB に接続済みであることを確認してください。")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // Database ID 入力
            VStack(alignment: .leading, spacing: 6) {
                Text("Database ID")
                    .font(.system(size: 12, weight: .medium))
                TextField("xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx", text: $databaseIdInput)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.body, design: .monospaced))
                Text("Notion DB の URL（notion.so/<ID>?...）の <ID> 部分。ハイフン有無どちらでも可。")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // ホットキー設定
            VStack(alignment: .leading, spacing: 6) {
                Text("ショートカットキー")
                    .font(.system(size: 12, weight: .medium))
                KeyboardShortcuts.Recorder(for: .toggleQuickTask)
                Text("空欄にすると無効化されます。")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // 自動起動
            VStack(alignment: .leading, spacing: 6) {
                Text("起動")
                    .font(.system(size: 12, weight: .medium))
                Toggle("Mac ログイン時に自動起動", isOn: Binding(
                    get: { launchService.isEnabled },
                    set: { newValue in
                        if newValue {
                            launchService.enable()
                        } else {
                            launchService.disable()
                        }
                    }
                ))
                .toggleStyle(.switch)
                if let err = launchService.lastError {
                    Text(err)
                        .font(.caption)
                        .foregroundColor(.red)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("有効にするには、このアプリを /Applications フォルダに配置してください。")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Divider()

            HStack {
                if let msg = savedMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundColor(.green)
                }
                Spacer()
                Button("閉じる") {
                    dismiss()
                }
                Button("保存") {
                    save()
                }
                .buttonStyle(.borderedProminent)
                .disabled(tokenInput.isEmpty || databaseIdInput.isEmpty)
                .keyboardShortcut(.return, modifiers: .command)
            }
        }
        .padding(24)
        .frame(width: 480)
        .onAppear {
            tokenInput = settings.token
            databaseIdInput = settings.databaseId
            launchService.refresh()
        }
    }

    private func save() {
        settings.token = tokenInput
        settings.databaseId = databaseIdInput
        settings.save()
        savedMessage = "保存しました"
        // 少し経ってから閉じる
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            dismiss()
        }
    }
}
