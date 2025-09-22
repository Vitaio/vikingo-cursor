import AppKit
import SwiftUI

final class CursorOverlayWindow: NSWindow {
    private let ringView = RingViewWrapper()

    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 10, height: 10),
                   styleMask: [.borderless],
                   backing: .buffered,
                   defer: false)

        isReleasedWhenClosed = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        ignoresMouseEvents = true
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]

        contentView = NSHostingView(rootView: ringView)
        updateFrameForCurrentSettings()
    }

    func move(to screenPoint: NSPoint) {
        updateFrameForCurrentSettings()
        let size = CGFloat(AppSettings.shared.ringDiameter)
        let origin = NSPoint(x: screenPoint.x - size / 2,
                             y: screenPoint.y - size / 2)
        setFrameOrigin(origin)
    }

    private func updateFrameForCurrentSettings() {
        let size = CGFloat(AppSettings.shared.ringDiameter)
        setFrame(NSRect(x: frame.origin.x, y: frame.origin.y, width: size, height: size), display: false)
        (contentView as? NSHostingView<RingViewWrapper>)?.rootView = ringView
        contentView?.setFrameSize(NSSize(width: size, height: size))
    }
}

struct RingViewWrapper: View {
    @ObservedObject private var settings = AppSettings.shared

    // Pulzus (mindkét gomb), és “press” (csak bal gombra) állapotok
    @State private var pulseActive = false
    @State private var isPressing = false

    var body: some View {
        let diameter  = CGFloat(settings.ringDiameter)
        let thickness = CGFloat(settings.ringThickness)

        let pressScale = CGFloat(settings.pressScale)               // 0.85 ... 1.0 (UI)
        let snapDelay  = settings.pressDelayMs / 1000.0             // ms → s
        let spring     = Animation.interpolatingSpring(
            stiffness: settings.springStiffness,
            damping: settings.springDamping
        )

        ZStack {
            // Fő gyűrű – aktív szín (bal/jobb) + press skála
            RingShape(lineWidth: thickness)
                .stroke(Color(nsColor: settings.activeNSColor).opacity(settings.opacity),
                        lineWidth: thickness)
                .frame(width: diameter, height: diameter)
                .scaleEffect(settings.enablePress && isPressing ? pressScale : 1.0)
                .opacity(settings.isPreferencesVisible ? 0.35 : 1.0) // prefs alatt halvány

            // Pulzus hullám – röviden kifutó gyűrű (mindkét gombnál)
            if settings.enablePulse && pulseActive && !settings.isPreferencesVisible {
                RingShape(lineWidth: thickness)
                    .stroke(Color(nsColor: settings.activeNSColor).opacity(min(settings.opacity, 0.6)),
                            lineWidth: thickness)
                    .frame(width: diameter, height: diameter)
                    .scaleEffect(1.18)
                    .opacity(0.0)
                    .transition(.opacity)
            }
        }
        .background(Color.clear)
        .onChange(of: settings.pulseToken) { _, _ in
            // Pulzus mindig, ha engedélyezett
            if settings.enablePulse { runPulse() }
            // Press: csak bal kattintásnál és ha engedélyezve van
            if settings.enablePress && settings.currentButton == .left {
                runPress(delay: snapDelay, spring: spring)
            }
        }
    }

    private func runPulse() {
        pulseActive = true
        withAnimation(.easeOut(duration: 0.18)) { /* fade-out a Transition kezeli */ }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { pulseActive = false }
    }

    private func runPress(delay: TimeInterval, spring: Animation) {
        withAnimation(.none) { isPressing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(spring) { isPressing = false }
        }
    }
}

struct RingShape: Shape {
    let lineWidth: CGFloat
    func path(in rect: CGRect) -> Path {
        let inset = lineWidth / 2.0
        return Path(ellipseIn: rect.insetBy(dx: inset, dy: inset))
    }
}
