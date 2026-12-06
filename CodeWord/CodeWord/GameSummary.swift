//
//  GameSummary.swift
//  CodeWord
//

import SwiftUI

struct GameSummary: View {
    // MARK: Data In
    let game: CodeBreaker
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading) {
            // the last attempt looks like it did in the game, a new game shows faded empty pegs
            HStack {
                CodeView(code: lastAttempt, selection: .constant(-1))
            }
            .opacity(game.attempts.isEmpty ? 0.3 : 1)
            .frame(maxHeight: 50)
            Text("^[\(game.attempts.count) attempt](inflect: true)")
        }
    }
    
    var lastAttempt: Code {
        game.attempts.last ?? Code(kind: .unknown, pegCount: game.pegCount)
    }
}

#Preview {
    List {
        GameSummary(game: CodeBreaker(masterWord: "SWIFT"))
    }
}
