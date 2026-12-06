//
//  GameList.swift
//  swift-course
//
//  Created by mac on 6.12.2026.
//

import SwiftUI

struct GameList: View {
    // MARK: Data Shared with Me
    @Binding var selection: CodeBreaker?
    
    // MARK: Data Owned by Me
    @State private var games: [CodeBreaker] = []
    
    // MARK: - Body
    
    var body: some View {
        List(selection: $selection) {
            ForEach(games) { game in
                NavigationLink(value: game) {
                    GameSummary(game: game)
                }
                .contextMenu {
                    deleteButton(for: game)
                }
            }
            .onDelete { offsets in
                games.remove(atOffsets: offsets)
            }
            .onMove { offsets, destination in
                games.move(fromOffsets: offsets, toOffset: destination)
            }
        }
        .onChange(of: games) {
            clearSelectionIfDeleted()
        }
        .listStyle(.plain)
        .toolbar {
            Button("Add Game", systemImage: "plus", action: addGame)
            EditButton()
        }
        .onAppear {
            addSampleGames()
        }
    }
    
    func addGame() {
        withAnimation {
            games.append(CodeBreaker(name: "Untitled", pegChoices: ["red", "blue"], pegCount: 4))
        }
    }
    
    func deleteButton(for game: CodeBreaker) -> some View {
        Button("Delete", systemImage: "minus.circle", role: .destructive) {
            withAnimation {
                games.removeAll { $0 == game }
            }
        }
    }
    
    func clearSelectionIfDeleted() {
        if let selection, !games.contains(selection) {
            self.selection = nil
        }
    }
    
    // onAppear can happen many times (on iPhone every time we come back), so only the first one adds
    func addSampleGames() {
        if games.isEmpty {
            games.append(CodeBreaker(name: "Mastermind", pegChoices: ["red", "blue", "green", "yellow"], pegCount: 4))
            games.append(CodeBreaker(name: "Earth Tones", pegChoices: ["orange", "brown", "black", "yellow", "green"], pegCount: 5))
            games.append(CodeBreaker(name: "Emoji", pegChoices: ["😀", "🥳", "😎", "🤪"], pegCount: 3))
            selection = games.randomElement()
        }
    }
}

#Preview {
    @Previewable @State var selection: CodeBreaker?
    NavigationStack {
        GameList(selection: $selection)
    }
}
