import SwiftUI
import AppKit
import Combine

enum MouseButton { case none, left, right }

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    // ====== Core appearance ======
    @Published var ringDiameter: Double { didSet { UserDefaults.standard.set(ringDiameter, forKey: "ringDiameter") } }
    @Published var ringThickness: Double { didSet { UserDefaults.standard.set(ringThickness, forKey: "ringThickness") } }
    @Published var opacity: Double { didSet { UserDefaults.standard.set(opacity, forKey: "opacity") } }

    // ====== Colors ======
    @Published var leftColorHex: String  { didSet { UserDefaults.standard.set(leftColorHex,  forKey: "leftColorHex") } }
    @Published var rightColorHex: String { didSet { UserDefaults.standard.set(rightColorHex, forKey: "rightColorHex") } }

    // ====== Click feedback options ======
    @Published var enablePulse: Bool { didSet { UserDefaults.standard.set(enablePulse, forKey: "enablePulse") } }
    @Published var enablePress: Bool { didSet { UserDefaults.standard.set(enablePress, forKey: "enablePress") } }
    /// 0.85 ... 1.0 – mennyire “jöjjön közelebb” (scale)
    @Published var pressScale: Double { didSet { UserDefaults.standard.set(pressScale, forKey: "pressScale") } }
    /// 0.0 ... 1.0 – felhasználóbarát “rugalmas” skála (belül stiffness/damping)
    @Published var pressBounce: Double { didSet { UserDefaults.standard.set(pressBounce, forKey: "pressBounce") } }
    /// késleltetés ms-ban a visszapattanás előtt
    @Published var pressDelayMs: Double { didSet { UserDefaults.standard.set(pressDelayMs, forKey: "pressDelayMs") } }

    // ====== Runtime ======
    @Published var currentButton: MouseButton = .none
    @Published private(set) var pulseToken: UUID = UUID()

    // Preferences láthatóság – ha igaz, a HUD elrejtődik
    @Published var isPreferencesVisible: Bool = false

    // Computed színek
    var leftNSColor: NSColor  { NSColor(hex: leftColorHex)  ?? .systemRed }
    var rightNSColor: NSColor { NSColor(hex: rightColorHex) ?? .systemBlue }

    var activeNSColor: NSColor {
        switch currentButton {
        case .left, .none: return leftNSColor
        case .right:       return rightNSColor
        }
    }

    // Spring paraméterek a "Bounce" alapján (kényelmes kontroll)
    var springStiffness: CGFloat {
        // 200 ... 500
        CGFloat(200 + (300 * pressBounce))
    }
    var springDamping: CGFloat {
        // 30 ... 10 (minél nagyobb a bounce, annál kisebb a damping)
        CGFloat(30 - (20 * pressBounce))
    }

    private init() {
        let d = UserDefaults.standard
        ringDiameter  = d.object(forKey: "ringDiameter") as? Double ?? 120
        ringThickness = d.object(forKey: "ringThickness") as? Double ?? 6
        opacity       = d.object(forKey: "opacity") as? Double ?? 0.9

        leftColorHex  = d.string(forKey: "leftColorHex")  ?? "#FF3B30" // piros
        rightColorHex = d.string(forKey: "rightColorHex") ?? "#0A84FF" // kék

        enablePulse   = d.object(forKey: "enablePulse") as? Bool ?? true
        enablePress   = d.object(forKey: "enablePress") as? Bool ?? true
        pressScale    = d.object(forKey: "pressScale") as? Double ?? 0.92
        pressBounce   = d.object(forKey: "pressBounce") as? Double ?? 0.6
        pressDelayMs  = d.object(forKey: "pressDelayMs") as? Double ?? 12
    }

    func nudgeForRedraw() { objectWillChange.send() }

    func triggerPulse() { pulseToken = UUID() }
}

// NSColor segéd
extension NSColor {
    convenience init?(hex: String) {
        var str = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if str.hasPrefix("#") { str.removeFirst() }
        guard str.count == 6,
              let r = Int(str.prefix(2), radix: 16),
              let g = Int(str.dropFirst(2).prefix(2), radix: 16),
              let b = Int(str.dropFirst(4).prefix(2), radix: 16) else { return nil }
        self.init(srgbRed: CGFloat(r) / 255.0,
                  green: CGFloat(g) / 255.0,
                  blue: CGFloat(b) / 255.0,
                  alpha: 1.0)
    }

    func toHexString() -> String {
        guard let rgb = usingColorSpace(.sRGB) else { return "#FF3B30" }
        let r = Int(round(rgb.redComponent * 255))
        let g = Int(round(rgb.greenComponent * 255))
        let b = Int(round(rgb.blueComponent * 255))
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
