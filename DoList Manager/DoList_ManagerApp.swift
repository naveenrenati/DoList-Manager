//
//  todo_llist_managerApp.swift
//  todo-llist-manager
//

import SwiftUI
import SwiftData
import AppKit

// MARK: - App Entry

@main
struct todo_llist_managerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        // All UI is in the NSPanel via AppDelegate.
        Settings { EmptyView() }
    }
}

// MARK: - AppDelegate

class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { return true }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var panel: FloatingPanel!
    var container: ModelContainer!
    var eventMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Never show in Dock or App Switcher
        NSApp.setActivationPolicy(.accessory)

        // ── ModelContainer ───────────────────────────────────────
        do {
            container = try ModelContainer(for: TodoList.self, TodoItem.self)
        } catch {
            // Fallback to in-memory store if schema is corrupted during dev
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            container = try! ModelContainer(for: TodoList.self, TodoItem.self, configurations: config)
        }

        // ── Status bar icon ──────────────────────────────────────
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "checklist",
                accessibilityDescription: "Todo Lists"
            )
            button.action = #selector(togglePanel(_:))
            button.target = self
        }

        // ── Panel (no arrow, no title bar, non-activating) ───────
        // .nonactivatingPanel = never steals focus from the active app,
        // so the frontmost app's menu bar stays visible.
        panel = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 380),
            styleMask: [.nonactivatingPanel, .fullSizeContentView, .borderless],
            backing: .buffered,
            defer: false
        )
        panel.hasShadow    = true
        panel.level        = .statusBar
        panel.isOpaque     = false
        panel.isMovable    = false
        panel.backgroundColor = .clear

        let rootView = ContentView()
            .modelContainer(container)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

        panel.contentView = NSHostingView(rootView: rootView)

        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(spaceDidChange),
            name: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil
        )

        // Automatically open when launched for the first time
        DispatchQueue.main.async {
            self.openPanel()
        }
    }

    // Automatically open if the user clicks the app icon in Launchpad/Applications folder while it's already running
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !panel.isVisible {
            openPanel()
        }
        return true
    }
    @objc func spaceDidChange() {
        if panel.isVisible {
            closePanel()
        }
    }

    @objc func togglePanel(_ sender: Any?) {
        if panel.isVisible {
            closePanel()
        } else {
            openPanel()
        }
    }

    private func openPanel() {
        guard let button = statusItem.button,
              let buttonWindow = button.window else { return }

        // Center panel horizontally under the status bar icon
        let buttonScreenRect = buttonWindow.convertToScreen(button.frame)
        let panelW: CGFloat = 400
        let panelH: CGFloat = 380
        let x = buttonScreenRect.midX - panelW / 2
        let y = buttonScreenRect.minY - panelH - 4   // 4 pt gap below menu bar

        panel.setFrameOrigin(NSPoint(x: x, y: y))
        panel.makeKeyAndOrderFront(nil)

        // Close automatically when user clicks anywhere outside the panel
        eventMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            self?.closePanel()
        }
    }

    private func closePanel() {
        panel.orderOut(nil)
        if let m = eventMonitor {
            NSEvent.removeMonitor(m)
            eventMonitor = nil
        }
    }
}
