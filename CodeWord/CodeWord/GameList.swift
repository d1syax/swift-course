//
//  GameList.swift
//  CodeWord
//

import SwiftUI

struct GameList: View {
    // MARK: Data In
    @Environment(\.words) var words
    @Environment(\.settings) var settings
    
    // MARK: Data Shared with Me
    @Binding var selection: CodeBreaker?
    
    // MARK: Data Owned by Me
    @State private var games: [CodeBreaker] = []
    @State private var showSettings = false
    
    // MARK: - Body
    
    var body: some View {
        List(selection: $selection) {
            ForEach(gamesByRecency) { game in
                NavigationLink(value: game) {
                    GameSummary(game: game)
                }
            }
        }
        .listStyle(.plain)
        .toolbar {
            Button("Add Game", systemImage: "plus", action: addGame)
            settingsButton
        }
    }
    
    // the game with the most recent attempt (or the newest game) first
    var gamesByRecency: [CodeBreaker] {
        games.sorted { $0.lastActivity > $1.lastActivity }
    }
    
    func addGame() {
        let game = CodeBreaker(masterWord: words.randomWord(length: Int.random(in: 3...6)))
        withAnimation {
            games.append(game)
            selection = game
        }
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

#Preview {
    @Previewable @State var selection: CodeBreaker?
    NavigationStack {
        GameList(selection: $selection)
    }
}
