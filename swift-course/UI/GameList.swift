//
//  GameList.swift
//  swift-course
//
//  Created by mac on 6.12.2026.
//

import SwiftUI
import SwiftData

struct GameList: View {
    // MARK: Data In
    @Environment(\.modelContext) private var modelContext
    
    // MARK: Data Shared with Me
    @Binding var selection: CodeBreaker?
    // the database is the source of truth, this is read-only. Its sort and filter are set in init
    @Query private var games: [CodeBreaker]
    
    // MARK: Data Owned by Me
    @State private var gameToEdit: CodeBreaker?
    
    enum SortOption: CaseIterable {
        case name
        case recent
        case completed
        
        // UI text in one place (a good place for localization too)
        var title: String {
            switch self {
            case .name: "Sort by Name"
            case .recent: "Recent"
            case .completed: "Completed"
            }
        }
    }
    
    // @Query can only be customized in init, that's why the picker and the search live in GameChooser
    init(selection: Binding<CodeBreaker?>, sortBy sortOption: SortOption = .name, nameContains search: String = "") {
        _selection = selection
        // #Predicate can't call lowercased(), but it can use constants. SQL search is case-sensitive
        let lowercaseSearch = search.lowercased()
        let capitalizedSearch = search.capitalized
        let completedOnly = sortOption == .completed
        let predicate = #Predicate<CodeBreaker> { game in
            (!completedOnly || game.isOver)
            && (search.isEmpty || game.name.contains(lowercaseSearch) || game.name.contains(capitalizedSearch))
        }
        switch sortOption {
        case .name:
            _games = Query(filter: predicate, sort: \CodeBreaker.name, order: .forward)
        case .recent, .completed:  // completed games are sorted like recent ones
            _games = Query(filter: predicate, sort: \CodeBreaker.lastAttemptDate, order: .reverse)
        }
    }
    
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
                for offset in offsets {
                    modelContext.delete(games[offset])
                }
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
                // editing replaces the old game with the edited copy, a new game has no old one
                if games.contains(gameToEdit) {
                    modelContext.delete(gameToEdit)
                }
                modelContext.insert(copyOfGameToEdit)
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
                modelContext.delete(game)
            }
        }
    }
    
    func clearSelectionIfDeleted() {
        if let selection, !games.contains(selection) {
            self.selection = nil
        }
    }
    
    // onAppear can happen many times (on iPhone every time we come back), so only the first one adds
    // games doesn't update right after insert (only on the next UI pass), so no selecting here
    func addSampleGames() {
        // fetchCount only counts in the database, it doesn't bring the games over
        if let count = try? modelContext.fetchCount(FetchDescriptor<CodeBreaker>()), count == 0 {
            modelContext.insert(CodeBreaker(name: "Mastermind", pegChoices: ["red", "blue", "green", "yellow"], pegCount: 4))
            modelContext.insert(CodeBreaker(name: "Earth Tones", pegChoices: ["orange", "brown", "black", "yellow", "green"], pegCount: 5))
            modelContext.insert(CodeBreaker(name: "Emoji", pegChoices: ["😀", "🥳", "😎", "🤪"], pegCount: 3))
        }
    }
}

#Preview(traits: .swiftData) {
    @Previewable @State var selection: CodeBreaker?
    NavigationStack {
        GameList(selection: $selection)
    }
}
