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
    @State private var gameToEdit: CodeBreaker?
    
    // MARK: - Body
    
    var body: some View {
        List(selection: $selection) {
            ForEach(games) { game in
                NavigationLink(value: game) {
                    GameSummary(game: game)
                }
                .contextMenu {
                    editButton(for: game) // editing a game
                    deleteButton(for: game)
                }
                .swipeActions(edge: .leading) {
                    editButton(for: game).tint(.accentColor) // editing a game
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
            addButton
            EditButton() // editing the List of games
        }
        .onAppear {
            addSampleGames()
        }
    }
    
    func editButton(for game: CodeBreaker) -> some View {
        Button("Edit", systemImage: "pencil") {
            gameToEdit = game
        }
    }
    
    var addButton: some View {
        Button("Add Game", systemImage: "plus") {
            gameToEdit = CodeBreaker(name: "Untitled", pegChoices: ["red", "blue"], pegCount: 4)
        }
        .sheet(isPresented: showGameEditor) {
            gameEditor
        }
    }
    
    @ViewBuilder
    var gameEditor: some View {
        if let gameToEdit {
            // the editor changes a copy, so Cancel leaves the original alone
            // (and changing the pegs restarts the game for free)
            let copyOfGameToEdit = CodeBreaker(name: gameToEdit.name, pegChoices: gameToEdit.pegChoices, pegCount: gameToEdit.pegCount)
            GameEditor(game: copyOfGameToEdit) {
                if let index = games.firstIndex(of: gameToEdit) {
                    games[index] = copyOfGameToEdit
                } else {
                    games.insert(copyOfGameToEdit, at: 0)
                }
            }
        }
    }
    
    // the sheet is shown exactly when there is a game to edit, so there is no second @State to keep in sync
    var showGameEditor: Binding<Bool> {
        Binding<Bool>(
            get: { gameToEdit != nil },
            set: { newValue in
                if !newValue {
                    gameToEdit = nil
                }
            }
        )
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
