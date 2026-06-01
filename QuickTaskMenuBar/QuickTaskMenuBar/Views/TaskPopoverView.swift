// メニューバーアイコンを押した時に表示されるポップオーバー本体。
// タスク名・カレンダー・ステータスピル・追加ボタンを縦に並べる。

import SwiftUI
import AppKit

struct TaskPopoverView: View {
    @StateObject private var vm = TaskFormViewModel()
    @StateObject private var settings = SettingsStore.shared

    /// ポップオーバーの幅。ステータスピル 3 つが横並びで収まるサイズ。
    private let popoverWidth: CGFloat = 250

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            content
        }
        .frame(width: popoverWidth)
        // 設定が完了したタイミング（false → true）でも再ロードされるよう id を指定
        .task(id: settings.isConfigured) {
            if settings.isConfigured {
                await vm.loadDatabase()
            }
        }
    }

    // MARK: ヘッダ（タイトル＋設定ボタン）

    private var header: some View {
        HStack {
            Text("Quick Task")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
            Spacer()
            Button {
                openSettings()
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: 本体

    @ViewBuilder
    private var content: some View {
        if !settings.isConfigured {
            noConfigView
        } else {
            formView
        }
    }

    // MARK: 未設定時の案内

    private var noConfigView: some View {
        VStack(spacing: 10) {
            Image(systemName: "key")
                .font(.system(size: 26))
                .foregroundColor(.secondary)
            Text("初回設定が必要です")
                .font(.headline)
            Text("右上の歯車から Notion Token を設定してください")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("設定を開く") {
                openSettings()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 14)
    }

    // MARK: フォーム

    private var formView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // タスク名
            section(title: "タスク名") {
                TextField("タスク名を入力 (必須)", text: $vm.title)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        Task { await submitAndCloseIfNeeded() }
                    }
            }

            // 日付（DatePicker(.graphical) は固定サイズなので中央寄せで配置）
            section(title: "日付") {
                HStack {
                    Spacer(minLength: 0)
                    DatePicker(
                        "",
                        selection: $vm.dueDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    Spacer(minLength: 0)
                }
            }

            // ステータス
            section(title: "ステータス") {
                statusPills
            }

            // 追加ボタン
            Button {
                Task { await submitAndCloseIfNeeded() }
            } label: {
                HStack {
                    Spacer()
                    if vm.isLoading {
                        ProgressView().scaleEffect(0.55).controlSize(.small)
                    } else {
                        Text("追加する")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(vm.title.trimmingCharacters(in: .whitespaces).isEmpty || vm.isLoading)
            .keyboardShortcut(.return, modifiers: .command)

            // フィードバック
            if let error = vm.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(10)
    }

    // MARK: ステータスピル群

    private var statusPills: some View {
        HStack(spacing: 6) {
            Spacer(minLength: 0)
            if vm.statuses.isEmpty {
                if vm.errorMessage != nil {
                    Text("読み込み失敗")
                        .font(.caption)
                        .foregroundColor(.red)
                } else {
                    Text("読み込み中…")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                ForEach(vm.statuses) { option in
                    StatusPillButton(
                        option: option,
                        isSelected: vm.selectedStatusId == option.id
                    ) {
                        // 同じものをもう一度押したら解除（トグル動作）
                        if vm.selectedStatusId == option.id {
                            vm.selectedStatusId = nil
                        } else {
                            vm.selectedStatusId = option.id
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: 共通レイアウト

    @ViewBuilder
    private func section<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
            content()
        }
    }

    // MARK: 送信＋ポップオーバーを閉じる

    private func submitAndCloseIfNeeded() async {
        let success = await vm.submit()
        if success {
            // NotificationCenter 経由で確実に AppDelegate に伝える
            NotificationCenter.default.post(name: .closeQuickTaskPopover, object: nil)
        }
    }

    // MARK: 設定ウィンドウを開く

    /// 設定ウィンドウを独立ウィンドウとして開く。
    /// 同時にポップオーバーを閉じることで、フォーカス競合を避ける。
    private func openSettings() {
        // 先にポップオーバーを閉じる
        NotificationCenter.default.post(name: .closeQuickTaskPopover, object: nil)
        // ポップオーバーを閉じる処理が走るのを待ってから設定ウィンドウを開く
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            NotificationCenter.default.post(name: .showQuickTaskSettings, object: nil)
        }
    }
}
