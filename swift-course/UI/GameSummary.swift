//
//  GameSummary.swift
//  swift-course
//
//  Created by mac on 5.12.2026.
//

import SwiftUI

struct GameSummary: View {
    // MARK: Data In
    let game: CodeBreaker
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(game.name).font(.title)
            PegChooser(choices: game.pegChoices)
                .frame(maxHeight: 50)
            Text("^[\(game.attempts.count) attempt](inflect: true)")
        }
    }
}

#Preview(traits: .swiftData) {
    List {
        GameSummary(game: CodeBreaker(name: "Preview", pegChoices: ["red", "cyan", "yellow"]))
    }
    List {
        GameSummary(game: CodeBreaker(name: "Preview", pegChoices: ["red", "cyan", "yellow"]))
    }
    .listStyle(.plain)
}
