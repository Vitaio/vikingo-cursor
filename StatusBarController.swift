import AppKit
import SwiftUI

final class StatusBarController {
    private let statusItem: NSStatusItem
    private let menu = NSMenu()
    private let highlighter = CursorHighlighter.shared

    init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let icon = NSImage(systemSymbolName: "cursorarrow.rays",
                           accessibilityDescription: "Vikingo Cursor")
        icon?.isTemplate = true
        statusItem.button?.image = icon
        statusItem.button?.imagePosition = .imageOnly
        constructMenu()
    }

    private func constructMenu() {
        let toggleItem = NSMenuItem(
            title: highlighter.isActive ? "Stop Highlight" : "Start Highlight",
            action: #selector(toggleHighlight),
            keyEquivalent: ""
        )
        toggleItem.target = self
        menu.addItem(toggleItem)

        let prefItem = NSMenuItem(title: "Preferences…",
                                  action: #selector(openPrefs),
                                  keyEquivalent: ",")
        prefItem.target = self
        menu.addItem(prefItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit Vikingo Cursor",
                                  action: #selector(quit),
                                  keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func toggleHighlight() {
        if highlighter.isActive { highlighter.stop() } else { highlighter.start() }
        menu.item(at: 0)?.title = highlighter.isActive ? "Stop Highlight" : "Start Highlight"
    }

    @objc private func openPrefs() {
        DispatchQueue.main.async {
            PreferencesWindowController.shared.show()
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
