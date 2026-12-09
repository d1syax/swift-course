//
//  GameList.swift
//  CodeWord
//

import SwiftUI
import SwiftData

struct GameList: View {
    // MARK: Data In
    @Environment(\.words) var words
    @Environment(\.settings) var settings
    @Environment(\.modelContext) private var modelContext
    
    // MARK: Data Shared with Me
    @Binding var selection: CodeBreaker?
    @Query private var games: [CodeBreaker]
    
    // MARK: Data Owned by Me
    @State private var showSettings = false
    
    enum Filter: CaseIterable {
        case all
        case completed
        case inProgress
        
        var title: String {
            switch self {
            case .all: "All"
            case .completed: "Completed"
            case .inProgress: "In Progress"
            }
        }
    }
    
    init(selection: Binding<CodeBreaker?>, filter: Filter = .all, wordContains search: String = "") {
        _selection = selection
        let word = search.uppercased()
        let showCompleted = filter != .inProgress
        let showInProgress = filter != .completed
        let predicate = #Predicate<CodeBreaker> { game in
            (game.isOver ? showCompleted : showInProgress)
            && (word.isEmpty
                || game.masterCode.word.contains(word)
                || game._attempts.contains { attempt in attempt.word.contains(word) })
        }
        _games = Query(filter: predicate, sort: \CodeBreaker.lastActivity, order: .reverse)
    }
    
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
                for offset in offsets {
                    delete(games[offset])
                }
            }
        }
        .listStyle(.plain)
        .toolbar {
            Button("Add Game", systemImage: "plus", action: addGame)
            settingsButton
        }
    }
    
    func addGame() {
        let game = CodeBreaker(masterWord: words.randomWord(length: Int.random(in: 3...6)))
        withAnimation {
            modelContext.insert(game)
            selection = game
        }
    }
    
    func deleteButton(for game: CodeBreaker) -> some View {
        Button("Delete", systemImage: "trash", role: .destructive) {
            withAnimation {
                delete(game)
            }
        }
    }
    
    func delete(_ game: CodeBreaker) {
        if selection == game {
            selection = nil
        }
        modelContext.delete(game)
    }
    
    var settingsButton: some View {
        Button("Settings", systemImage: "gear") {
            showSettings = true
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(settings: settings)
        }
    }
}

#Preview(traits: .swiftData) {
    @Previewable @State var selection: CodeBreaker?
    NavigationStack {
        GameList(selection: $selection)
    }
}
