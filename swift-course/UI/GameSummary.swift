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
    var size: Size = .large
    
    enum Size {
        case compact
        case regular
        case large
        
        var larger: Size {
            switch self {
            case .compact: .regular
            default: .large
            }
        }
        
        var smaller: Size {
            switch self {
            case .large: .regular
            default: .compact
            }
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        // AnyLayout lets the same views switch layouts (and animate it)
        let layout = size == .compact ? AnyLayout(HStackLayout()) : AnyLayout(VStackLayout(alignment: .leading))
        layout {
            Text(game.name).font(size == .compact ? .body : .title)
            PegChooser(choices: game.pegChoices)
                .frame(maxHeight: size == .compact ? 35 : 50)
            if size == .large {
                Text("^[\(game.attempts.count) attempt](inflect: true)")
            }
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
