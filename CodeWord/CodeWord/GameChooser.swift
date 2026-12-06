//
//  GameChooser.swift
//  CodeWord
//

import SwiftUI

struct GameChooser: View {
    // MARK: Data Owned by Me
    @State private var selection: CodeBreaker?
    
    // MARK: - Body
    
    var body: some View {
        // on iPhone this is a stack, on iPad and Mac the list and the game are side by side
        NavigationSplitView(columnVisibility: .constant(.all)) {
            GameList(selection: $selection)
                .navigationTitle("Code Word")
        } detail: {
            if let selection {
                CodeBreakerView(game: selection)
                    .navigationTitle("\(selection.pegCount) letters")
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("Start a new game with +")
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview {
    GameChooser()
}
