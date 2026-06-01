# QuickTaskMenuBar

macOS のメニューバーから Notion データベースへ素早くタスクを追加できる常駐アプリ。

タスク名・期限・ステータスを 1 ポップオーバーで入力し、`⌘⇧T` でいつでも呼び出せる。

## 特徴

- メニューバー常駐（Dock 非表示）
- グローバルホットキー（既定 `⌘⇧T`、変更可能）
- Notion API（公式 REST API）への直接登録
- Notion 風のカラーピル UI でステータス選択
- ステータス選択肢は対象 DB から動的取得（増減してもアプリ側修正不要）
- Mac ログイン時の自動起動（SMAppService）
- Token は macOS Keychain で安全に保管

## スクリーンショット

> （ここにポップオーバーと設定画面のスクリーンショットを貼る）

## 動作環境

- macOS 13 Ventura 以降（推奨: macOS 14+）
- Xcode 15 以降（ビルド時）
- Notion ワークスペースと Integration Token

## セットアップ

### 1. Notion 側の準備

1. [Notion Integrations](https://www.notion.so/my-integrations) で **Internal Integration** を作成
2. 「内部インテグレーションシークレット」（`ntn_...`）をコピー
3. 登録先の Notion データベースを開き、`...` メニュー → **接続 → 接続を追加** で作成した Integration を追加

### 2. データベースに用意するプロパティ

| プロパティ名 | タイプ | 必須 |
|---|---|---|
| 名前 | Title | ✅ |
| 期限 | Date | ✅ |
| ステータス | Status | ⭕（無くても動作するがピル UI が空になる） |

プロパティ名は固定ではなく、Notion 側の名称に合わせて `NotionClient.swift` 内の引数既定値を変更してください。

### 3. ビルド

```bash
git clone https://github.com/RenHaraguchi/quick-task-menu-bar.git
cd quick-task-menu-bar
open QuickTaskMenuBar/QuickTaskMenuBar.xcodeproj
```

Xcode で：

1. `Signing & Capabilities` → Team を自分の Apple ID に設定
2. `App Sandbox` → **Network → Outgoing Connections (Client)** をオン
3. `⌘R` でビルド & 実行

### 4. アプリ内の初期設定

1. メニューバーの DB アイコンをクリック
2. 右上の歯車 → 設定画面
3. **Notion Integration Token** と **Database ID** を入力して保存
   - Database ID は Notion DB の URL（`notion.so/<32桁ID>?...`）の `<32桁ID>` 部分
4. 必要なら **ショートカットキー** を変更
5. **Mac ログイン時に自動起動** を ON（`/Applications` 配下に置いた状態で有効）

### 5. 常駐化

1. Xcode で **Product → Archive**
2. Organizer → **Distribute App → Custom → Copy App** で `.app` をエクスポート
3. `/Applications` にドラッグ
4. 初回は右クリック → 開く で Gatekeeper を承認

## アーキテクチャ概要

```
┌─────────────────────────────────────────────┐
│  Menu Bar (NSStatusItem)                    │
│           │ click / ⌘⇧T                     │
│           ▼                                  │
│  Popover (NSPopover + SwiftUI)              │
│    ├─ TaskPopoverView                       │
│    │   └─ TaskFormViewModel                 │
│    └─ Settings Window (NSWindow + SwiftUI)  │
└──────────┬───────────────────┬──────────────┘
           │                   │
           ▼                   ▼
   ┌────────────────┐  ┌────────────────────┐
   │  NotionClient  │  │  KeychainStore     │ → macOS Keychain (Token)
   │  (URLSession)  │  │  SettingsStore     │ → UserDefaults (DB ID)
   └───────┬────────┘  │  LaunchAtLoginSvc  │ → SMAppService
           │           └────────────────────┘
           ▼
   ┌────────────────┐
   │   Notion API   │  (HTTPS / REST)
   └────────────────┘
```

### 主要コンポーネント

| レイヤー | ファイル | 役割 |
|---|---|---|
| エントリ | `QuickTaskMenuBarApp.swift` | `@main`, `AppDelegate`, NSStatusItem, NSPopover, ホットキー |
| UI | `Views/TaskPopoverView.swift` | タスク追加フォーム |
| UI | `Views/SettingsView.swift` | 設定画面 |
| UI | `Views/StatusPillButton.swift` | Notion 風ピル |
| ViewModel | `ViewModels/TaskFormViewModel.swift` | フォーム状態と送信ロジック |
| Service | `Services/NotionClient.swift` | Notion REST API |
| Service | `Services/KeychainStore.swift` | Keychain への Token 保存 |
| Service | `Services/SettingsStore.swift` | UserDefaults への設定保存 |
| Service | `Services/LaunchAtLoginService.swift` | SMAppService で自動起動 |
| Service | `Services/KeyboardShortcutName.swift` | グローバルホットキー定義 |
| Model | `Models/NotionDatabase.swift` | DB スキーマのデコード |
| Model | `Models/NotionStatusOption.swift` | ステータス選択肢 |
| Model | `Models/NotionError.swift` | エラー型 |

## セキュリティ

- **Notion Token**: macOS Keychain（`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`）に暗号化保管。`com.hararen.QuickTaskMenuBar` の識別子で管理。
- **Database ID**: UserDefaults（プレーンテキスト）。機密性は低い（Token 無しではアクセス不可のため）。
- 通信は Notion API への HTTPS のみ。テレメトリ・解析サービスへの送信なし。

## 依存ライブラリ

- [sindresorhus/KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — グローバルホットキー（Swift Package Manager 経由）

その他は Apple 標準フレームワーク（SwiftUI / AppKit / Foundation / Security / ServiceManagement）のみ。

## ライセンス

MIT
