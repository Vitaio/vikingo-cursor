import SwiftUI
import AppKit

struct PreferencesView: View {
    @ObservedObject private var settings = AppSettings.shared
    @State private var leftColor: NSColor = AppSettings.shared.leftNSColor
    @State private var rightColor: NSColor = AppSettings.shared.rightNSColor

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Vikingo Cursor Preferences").font(.title3).bold()

            // MARK: Appearance
            GroupBox(label: Text("Appearance").font(.headline)) {
                VStack(spacing: 12) {
                    HStack {
                        Text("Ring size")
                        Slider(value: $settings.ringDiameter, in: 40...300, step: 1)
                        Text("\(Int(settings.ringDiameter)) px")
                            .frame(width: 70, alignment: .trailing)
                    }
                    HStack {
                        Text("Thickness")
                        Slider(value: $settings.ringThickness, in: 2...20, step: 1)
                        Text("\(Int(settings.ringThickness)) px")
                            .frame(width: 70, alignment: .trailing)
                    }
                    HStack {
                        Text("Opacity")
                        Slider(value: $settings.opacity, in: 0.2...1.0, step: 0.05)
                        Text(String(format: "%.0f%%", settings.opacity * 100))
                            .frame(width: 70, alignment: .trailing)
                    }
                }
                .padding(.top, 6)
            }

            // MARK: Colors
            GroupBox(label: Text("Colors").font(.headline)) {
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Text("Left click")
                        ColorPickerRepresentable(nsColor: $leftColor)
                            .onChange(of: leftColor) { _, newValue in
                                settings.leftColorHex = newValue.toHexString()
                                settings.nudgeForRedraw()
                            }
                        Spacer()
                        Circle()
                            .fill(Color(nsColor: leftColor))
                            .frame(width: 18, height: 18)
                            .overlay(Circle().stroke(.black.opacity(0.1), lineWidth: 1))
                    }
                    HStack(spacing: 12) {
                        Text("Right click")
                        ColorPickerRepresentable(nsColor: $rightColor)
                            .onChange(of: rightColor) { _, newValue in
                                settings.rightColorHex = newValue.toHexString()
                                settings.nudgeForRedraw()
                            }
                        Spacer()
                        Circle()
                            .fill(Color(nsColor: rightColor))
                            .frame(width: 18, height: 18)
                            .overlay(Circle().stroke(.black.opacity(0.1), lineWidth: 1))
                    }
                }
                .padding(.top, 6)
            }

            // MARK: Click feedback
            GroupBox(label: Text("Click feedback").font(.headline)) {
                VStack(spacing: 12) {
                    Toggle("Pulse animation on click", isOn: $settings.enablePulse)
                    Toggle("Press animation on left click", isOn: $settings.enablePress)

                    HStack {
                        Text("Press intensity")
                        Slider(value: $settings.pressScale, in: 0.85...1.0, step: 0.005)
                        Text(String(format: "%.0f%%", settings.pressScale * 100))
                            .frame(width: 60, alignment: .trailing)
                    }
                    .opacity(settings.enablePress ? 1.0 : 0.4)

                    HStack {
                        Text("Bounce")
                        Slider(value: $settings.pressBounce, in: 0.0...1.0, step: 0.01)
                        Text(String(format: "%.0f%%", settings.pressBounce * 100))
                            .frame(width: 60, alignment: .trailing)
                    }
                    .opacity(settings.enablePress ? 1.0 : 0.4)

                    HStack {
                        Text("Snap delay")
                        Slider(value: $settings.pressDelayMs, in: 0...60, step: 1)
                        Text("\(Int(settings.pressDelayMs)) ms")
                            .frame(width: 60, alignment: .trailing)
                    }
                    .opacity(settings.enablePress ? 1.0 : 0.4)

                    Text("While Preferences is open, the highlight is dimmed so it won't distract.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .padding(.top, 2)
                }
                .padding(.top, 6)
            }

            HStack {
                Button("Start") { CursorHighlighter.shared.start() }
                Button("Stop")  { CursorHighlighter.shared.stop()  }
                Spacer()
                Button("Close") { NSApp.keyWindow?.close() }
            }

            Spacer(minLength: 0)
            Text("Tip: Menüsor ikon → Preferences…").foregroundColor(.secondary)
        }
        .padding(20)
        .frame(width: 520)
        .onAppear {
            leftColor = settings.leftNSColor
            rightColor = settings.rightNSColor
        }
    }
}

struct ColorPickerRepresentable: NSViewRepresentable {
    @Binding var nsColor: NSColor
    func makeNSView(context: Context) -> NSColorWell {
        let well = NSColorWell()
        well.color = nsColor
        well.action = #selector(context.coordinator.changed)
        well.target = context.coordinator
        well.isBordered = true
        return well
    }
    func updateNSView(_ nsView: NSColorWell, context: Context) {
        nsView.color = nsColor
    }
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    final class Coordinator: NSObject {
        let parent: ColorPickerRepresentable
        init(_ parent: ColorPickerRepresentable) { self.parent = parent } // <-- FIX
        @objc func changed(_ sender: NSColorWell) { parent.nsColor = sender.color }
    }
}
