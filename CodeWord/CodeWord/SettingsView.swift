//
//  SettingsView.swift
//  CodeWord
//

import SwiftUI

struct SettingsView: View {
    // MARK: Data In
    @Environment(\.dismiss) var dismiss
    
    // MARK: Data Shared with Me
    @Bindable var settings: Settings
    
    // MARK: - Body
    
    var body: some View {
        // NavigationStack only for the title and the toolbar
        NavigationStack {
            Form {
                Section("Match colors") {
                    ColorPicker("Exact match", selection: $settings.exactMatchColor, supportsOpacity: false)
                    ColorPicker("Inexact match", selection: $settings.inexactMatchColor, supportsOpacity: false)
                    ColorPicker("No match", selection: $settings.noMatchColor, supportsOpacity: false)
                }
                Section("Pegs") {
                    Picker("Shape", selection: $settings.pegShape) {
                        ForEach(Settings.PegShape.allCases) { shape in
                            Text(shape.rawValue)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView(settings: Settings())
}
