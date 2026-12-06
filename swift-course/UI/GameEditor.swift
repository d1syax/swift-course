//
//  GameEditor.swift
//  swift-course
//
//  Created by mac on 6.12.2026.
//

import SwiftUI

struct GameEditor: View {
    // MARK: Data Shared with Me
    // @Bindable only allows $game.name, it is not @Binding
    @Bindable var game: CodeBreaker
    
    // MARK: - Body
    
    var body: some View {
        Form {
            Section("Name") {
                TextField("Name", text: $game.name)
            }
            Section("Pegs") {
                List {
                    ForEach(game.pegChoices.indices, id: \.self) { index in
                        // pegs are Strings (a color name or an emoji), so no ColorPicker here
                        TextField("Peg Choice \(index + 1)", text: $game.pegChoices[index])
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable var game = CodeBreaker(name: "Preview", pegChoices: ["orange", "purple"])
    GameEditor(game: game)
        .onChange(of: game.name) {
            print("game name changed to \(game.name)")
        }
        .onChange(of: game.pegChoices) {
            print("game pegs changed to \(game.pegChoices)")
        }
}
