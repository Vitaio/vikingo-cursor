import AppKit
import SwiftUI

final class PreferencesWindowController: NSWindowController, NSWindowDelegate {
    static let shared = PreferencesWindowController()

    private init() {
        let vc = NSHostingController(rootView: PreferencesView())
        let window = NSWindow(contentViewController: vc)
        window.title = "Vikingo Cursor Preferences"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.center()
        super.init(window: window)
        window.delegate = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func show() {
        AppSettings.shared.isPreferencesVisible = true
        guard let window = self.window else { return }
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        AppSettings.shared.isPreferencesVisible = false
    }
}
