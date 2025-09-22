import AppKit

final class CursorHighlighter {
    static let shared = CursorHighlighter()

    private var globalMonitors: [Any] = []
    private var localMonitors: [Any] = []
    private var overlayWindow: CursorOverlayWindow?
    private var refreshTimer: DispatchSourceTimer?

    private init() {}

    var isActive: Bool { overlayWindow != nil }

    func start() {
        guard overlayWindow == nil else { return }

        overlayWindow = CursorOverlayWindow()
        overlayWindow?.orderFrontRegardless()

        // Egérmozgás
        let gmMove = NSEvent.addGlobalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
        ) { [weak self] _ in self?.reposition() }
        if let gmMove { globalMonitors.append(gmMove) }

        let lmMove = NSEvent.addLocalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
        ) { [weak self] event in
            self?.reposition()
            return event
        }
        if let lmMove { localMonitors.append(lmMove) }

        // Kattintások (bal/jobb) – színváltás + pulzus/press
        let gmDown = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { event in
            AppSettings.shared.currentButton = (event.type == .leftMouseDown) ? .left : .right
            AppSettings.shared.triggerPulse()
        }
        if let gmDown { globalMonitors.append(gmDown) }

        let gmUp = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseUp, .rightMouseUp]) { _ in
            AppSettings.shared.currentButton = .none
        }
        if let gmUp { globalMonitors.append(gmUp) }

        let lmDown = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { event in
            AppSettings.shared.currentButton = (event.type == .leftMouseDown) ? .left : .right
            AppSettings.shared.triggerPulse()
            return event
        }
        if let lmDown { localMonitors.append(lmDown) }

        let lmUp = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseUp, .rightMouseUp]) { event in
            AppSettings.shared.currentButton = .none
            return event
        }
        if let lmUp { localMonitors.append(lmUp) }

        setupRefreshTimer()
    }

    func stop() {
        for m in globalMonitors { NSEvent.removeMonitor(m) }
        for m in localMonitors { NSEvent.removeMonitor(m) }
        globalMonitors.removeAll(); localMonitors.removeAll()

        teardownRefreshTimer()

        overlayWindow?.orderOut(nil)
        overlayWindow = nil
        AppSettings.shared.currentButton = .none
    }

    private func reposition() {
        overlayWindow?.move(to: NSEvent.mouseLocation)
    }

    // 60 Hz körüli frissítés – energiatakarékos, stabil
    private func setupRefreshTimer() {
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: .milliseconds(16), leeway: .milliseconds(4))
        timer.setEventHandler { [weak self] in self?.reposition() }
        timer.resume()
        refreshTimer = timer
    }

    private func teardownRefreshTimer() {
        refreshTimer?.cancel()
        refreshTimer = nil
    }
}
