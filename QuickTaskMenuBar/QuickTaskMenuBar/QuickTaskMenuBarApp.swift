// アプリのエントリポイント。
// メニューバーアイコン（NSStatusItem）とポップオーバー（NSPopover）の生成、
// グローバルホットキー（⌘⇧T）のハンドリングをここで行う。

import SwiftUI
import AppKit
import KeyboardShortcuts

@main
struct QuickTaskMenuBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // SwiftUI Scene は使わない（メニューバー常駐 + AppDelegate で独自管理）。
        // 設定ウィンドウは AppDelegate.showSettingsWindow() で生成する。
        Settings {
            EmptyView()
        }
    }
}

// MARK: - 通知名定義

extension Notification.Name {
    /// View からポップオーバーを閉じたい時に発行する通知
    static let closeQuickTaskPopover = Notification.Name("closeQuickTaskPopover")
    /// 設定ウィンドウを開きたい時に発行する通知
    static let showQuickTaskSettings = Notification.Name("showQuickTaskSettings")
}

// MARK: - AppDelegate

final class AppDelegate: NSObject, NSApplicationDelegate {
    static var shared: AppDelegate? {
        NSApplication.shared.delegate as? AppDelegate
    }

    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    /// ポップオーバー外クリック検出用のグローバルイベントモニター
    private var clickMonitor: Any?
    /// 設定ウィンドウ（独自管理）
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupPopover()
        setupHotKey()
        setupNotifications()
    }

    // MARK: ステータスバーアイコン

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.image = NSImage(
                systemSymbolName: "cylinder.split.1x2.fill",
                accessibilityDescription: "Quick Task"
            )
            button.image?.isTemplate = true
            button.action = #selector(togglePopover(_:))
            button.target = self
        }
        statusItem = item
    }

    // MARK: ポップオーバー

    private func setupPopover() {
        let pop = NSPopover()
        pop.behavior = .transient
        pop.contentViewController = NSHostingController(rootView: TaskPopoverView())
        popover = pop
    }

    // MARK: グローバルホットキー

    private func setupHotKey() {
        KeyboardShortcuts.onKeyUp(for: .toggleQuickTask) { [weak self] in
            self?.togglePopover(nil)
        }
    }

    // MARK: 通知の購読

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleClosePopover),
            name: .closeQuickTaskPopover,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleShowSettings),
            name: .showQuickTaskSettings,
            object: nil
        )
    }

    @objc private func handleClosePopover() {
        closePopover()
    }

    @objc private func handleShowSettings() {
        showSettingsWindow()
    }

    // MARK: アクション

    @objc func togglePopover(_ sender: Any?) {
        guard let popover, let button = statusItem?.button else { return }

        if popover.isShown {
            closePopover()
        } else {
            // 他アプリがフォアグラウンドでもポップオーバーを最前面に表示する
            NSApp.activate(ignoringOtherApps: true)
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
            startClickMonitor()
        }
    }

    /// 外部からポップオーバーを閉じるための公開メソッド
    func closePopover() {
        DispatchQueue.main.async { [weak self] in
            self?.popover?.close()
            self?.stopClickMonitor()
        }
    }

    // MARK: 設定ウィンドウ

    /// 設定ウィンドウを開く（無ければ作成、あれば前面に）。
    func showSettingsWindow() {
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView())
            // SwiftUI のサイズ要求が NSWindow に伝播してレイアウト無限ループを
            // 起こすのを防ぐ（macOS 13+）。
            if #available(macOS 13.0, *) {
                controller.sizingOptions = []
            }
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 480, height: 580),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "QuickTaskMenuBar 設定"
            window.contentViewController = controller
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    // MARK: 外クリックでポップオーバーを閉じる

    /// アプリ外のマウスクリックを検出してポップオーバーを閉じる。
    /// `NSPopover.behavior = .transient` だけでは、makeKey() でフォーカスを
    /// 取った場合に閉じない挙動があるため、自前で監視する。
    private func startClickMonitor() {
        stopClickMonitor()
        clickMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            self?.closePopover()
        }
    }

    private func stopClickMonitor() {
        if let monitor = clickMonitor {
            NSEvent.removeMonitor(monitor)
            clickMonitor = nil
        }
    }
}
