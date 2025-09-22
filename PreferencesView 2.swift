//
//  PreferencesView 2.swift
//  Vikingo Cursor
//
//  Created by Nagy Bence on 2025. 09. 22..
//


import SwiftUI
import AppKit

struct PreferencesView: View {
    @ObservedObject private var settings = AppSettings.shared
    @State private var leftColor: NSColor = AppSettings.shared.leftNSColor
    @State private var rightColor: NSColor = AppSettings.shared.rightNSColor

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Vikingo Cursor Preferences").font(.title3).bold()

            Group {
                HStack {
                    Text("Ring size")
                    Slider(value: $settings.ringDiameter, in: 40...300, step: 1)
                    Text("\(Int(settings.ringDiameter)) px").frame(width: 70, alignment: .trailing)
                }

                HStack {
                    Text("Thickness")
                    Slider(value: $settings.ringThickness, in: 2...20, step: 1)
                    Text("\(Int(settings.ringThickness)) px").frame(width: 70, alignment: .trailing)
                }

                HStack {
                    Text("Opacity")
                    Slider(value: $settings.opacity, in: 0.2...1.0, step: 0.05)
                    Text(String(format: "%.0f%%", settings.opacity * 100)).frame(width: 70, alignment: .trailing)
                }
            }

            Divider().padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                Text("Colors").font(.headline)

                HStack(spacing: 12) {
                    Text("Left click")
                    ColorPickerRepresentable(nsColor: $leftColor)
                        .onChange(of: leftColor) { _, newValue in
                            settings.leftColorHex = newValue.toHexString()
                            settings.nudgeForRedraw()
                        }
                }

                HStack(spacing: 12) {
                    Text("Right click")
                    ColorPickerRepresentable(nsColor: $rightColor)
                        .onChange(of: rightColor) { _, newValue in
                            settings.rightColorHex = newValue.toHexString()
                            settings.nudgeForRedraw()
                        }
                }
            }

            HStack {
                Button("Start") { CursorHighlighter.shared.start() }
                Button("Stop") { CursorHighlighter.shared.stop() }
            }

            Spacer()
            Text("Tip: Menüsor ikon → Preferences…").foregroundColor(.secondary)
        }
        .padding(20)
        .frame(width: 460)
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
        init(_ parent: ColorPickerRepresentable) { self.parent = parent }
        @objc func changed(_ sender: NSColorWell) {
            parent.nsColor = sender.color
        }
    }
}
