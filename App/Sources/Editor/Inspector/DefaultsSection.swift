//
//  DefaultsSection.swift
//  Slice
//
//  Created by rit3zh CX on 11/30/26.
//

import SliceCore
import SwiftUI

/// Saves this project's look, or its export settings, as what every new recording starts with.
struct DefaultsSection: View {
    enum Kind { case look, export }

    @ObservedObject var editor: EditorModel
    let kind: Kind
    @ObservedObject private var defaults = ProjectDefaults.shared
    @State private var problem: String?

    private var hasSaved: Bool { kind == .look ? defaults.look != nil : defaults.export != nil }
    private var isSaved: Bool {
        kind == .look ? defaults.look == editor.project.style : defaults.export == editor.project.export
    }

    var body: some View {
        PanelSection("New recordings", trailing: hasSaved ? AnyView(resetButton) : nil) {
            Button(action: save) {
                Label(isSaved ? "Used for new recordings" : "Use for new recordings",
                      systemImage: isSaved ? "checkmark" : "square.and.arrow.down")
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(WideButtonStyle())
            .help(kind == .look ? "Start every new recording with this background, frame, mockup, zoom and camera look"
                : "Start every new recording with these export settings")
            PanelNote(note)
            if let problem {
                Text(problem).font(.system(size: 12)).foregroundStyle(.orange)
            }
        }
        .animation(.snappy, value: isSaved)
        .animation(.snappy, value: hasSaved)
    }

    private var note: String {
        switch (kind, hasSaved) {
        case (.look, true): "New recordings start with your saved background, frame, mockup, zoom and camera look."
        case (.look, false): "New recordings start on a random wallpaper with Slice's standard frame."
        case (.export, true): "New recordings export with your saved settings."
        case (.export, false): "New recordings export with the settings of your last export."
        }
    }

    private var resetButton: some View {
        Button("Reset") {
            problem = nil
            kind == .look ? defaults.forgetLook() : defaults.forgetExport()
        }
        .buttonStyle(.plain)
        .font(.system(size: 12))
        .foregroundStyle(.secondary)
        .help(kind == .look ? "New recordings go back to a random wallpaper and Slice's standard frame. This project stays as it is."
            : "New recordings go back to the settings of the last export. This project stays as it is.")
    }

    private func save() {
        do {
            switch kind {
            case .look: try defaults.saveLook(editor.project.style, from: editor.bundle)
            case .export: try defaults.saveExport(editor.project.export)
            }
            problem = nil
        } catch {
            problem = "Couldn't save: \(error.localizedDescription)"
        }
    }
}
