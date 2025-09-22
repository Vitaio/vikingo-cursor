import SwiftUI

@main
struct VikingoCursorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Cmd + ,  – SwiftUI Settings (alternatív út a beállításokhoz)
        Settings {
            PreferencesView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItemController: StatusBarController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItemController = StatusBarController()
        NSApp.activate(ignoringOtherApps: true)
    }
}
