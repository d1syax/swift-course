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
    @Query private var games: [CodeBreaker]
    
    // MARK: Data Owned by Me
    @State private var gameToEdit: CodeBreaker?
    @State private var staticSummarySize: GameSummary.Size = .large
    @State private var dynamicSummarySizeMagnification: CGFloat = 1.0
    
    var summarySize: GameSummary.Size {
        staticSummarySize * dynamicSummarySizeMagnification
    }
    
    var summarySizeMagnifier: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                dynamicSummarySizeMagnification = value.magnification
            }
            .onEnded { value in
                staticSummarySize = staticSummarySize * value.magnification
                dynamicSummarySizeMagnification = 1.0
            }
    }
    
    enum SortOption: CaseIterable {
        case name
        case recent
        case completed
        
        var title: String {
            switch self {
            case .name: "Sort by Name"
            case .recent: "Recent"
            case .completed: "Completed"
            }
        }
    }
    
    init(selection: Binding<CodeBreaker?>, sortBy sortOption: SortOption = .name, nameContains search: String = "") {
        _selection = selection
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
        case .recent, .completed:
            _games = Query(filter: predicate, sort: \CodeBreaker.lastAttemptDate, order: .reverse)
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        List(selection: $selection) {
            ForEach(games) { game in
                NavigationLink(value: game) {
                    GameSummary(game: game, size: summarySize)
                }
                .contextMenu {
                    editButton(for: game)
                    deleteButton(for: game)
                }
                .swipeActions(edge: .leading) {
                    editButton(for: game).tint(.accentColor)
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
        .highPriorityGesture(summarySizeMagnifier)
        .toolbar {
            addButton
            EditButton()
        }
        .task {
            await addSampleGames()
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
            let copyOfGameToEdit = CodeBreaker(name: gameToEdit.name, pegChoices: gameToEdit.pegChoices, pegCount: gameToEdit.pegCount)
            GameEditor(game: copyOfGameToEdit) {
                if games.contains(gameToEdit) {
                    modelContext.delete(gameToEdit)
                }
                modelContext.insert(copyOfGameToEdit)
            }
        }
    }
    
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
    
    func addSampleGames() async {
        guard let count = try? modelContext.fetchCount(FetchDescriptor<CodeBreaker>()), count == 0 else { return }
        let paths = Bundle.main.paths(forResourcesOfType: "json", inDirectory: nil).sorted()
        for path in paths {
            if let (data, _) = try? await URLSession.shared.data(from: URL(fileURLWithPath: path)),
               let game = try? JSONDecoder().decode(CodeBreaker.self, from: data) {
                game.masterCode.randomize(from: game.pegChoices)
                modelContext.insert(game)
            }
        }
    }
}

extension GameSummary.Size {
    static func * (lhs: Self, rhs: CGFloat) -> Self {
        switch rhs {
        case 2.0...: lhs.larger.larger
        case 1.5...: lhs.larger
        case ...0.35: lhs.smaller.smaller
        case ...0.5: lhs.smaller
        default: lhs
        }
    }
}

#Preview(traits: .swiftData) {
    @Previewable @State var selection: CodeBreaker?
    NavigationStack {
        GameList(selection: $selection)
    }
}
