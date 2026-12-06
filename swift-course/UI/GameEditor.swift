//
//  GameEditor.swift
//  swift-course
//
//  Created by mac on 6.12.2026.
//

import SwiftUI

struct GameEditor: View {
    // MARK: Data In
    @Environment(\.dismiss) var dismiss
    
    // MARK: Data Shared with Me
    // @Bindable only allows $game.name, it is not @Binding
    @Bindable var game: CodeBreaker
    
    // MARK: Action Function
    let onChoose: () -> Void
    
    // MARK: Data Owned by Me
    @State private var showInvalidGameAlert = false
    
    // MARK: - Body
    
    var body: some View {
        // NavigationStack only for the toolbar, the sheet doesn't navigate
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $game.name)
                        .autocapitalization(.words)
                        .autocorrectionDisabled()
                        .onSubmit(done)
                }
                Section("Pegs") {
                    PegChoicesChooser(pegChoices: $game.pegChoices)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: done)
                        .alert("Invalid Game", isPresented: $showInvalidGameAlert) {
                            Button("OK") {
                                showInvalidGameAlert = false
                            }
                        } message: {
                            Text("A game must have a name and more than one unique peg.")
                        }
                }
            }
        }
    }
    
    func done() {
        if game.isValid {
            onChoose()
            dismiss()
        } else {
            showInvalidGameAlert = true
        }
    }
}

// UI code on top of the Model
extension CodeBreaker {
    var isValid: Bool {
        !name.isEmpty && Set(pegChoices).count >= 2
    }
}

#Preview(traits: .swiftData) {
    @Previewable var game = CodeBreaker(name: "Preview", pegChoices: ["orange", "purple"])
    GameEditor(game: game) {
        print("game name changed to \(game.name)")
        print("game pegs changed to \(game.pegChoices)")
    }
}
