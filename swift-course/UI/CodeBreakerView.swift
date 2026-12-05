//
//  CodeBreakerView.swift
//  swift-course
//
//  Created by mac on 11.11.2026.
//

import SwiftUI

struct CodeBreakerView: View {
    // MARK: Data Owned by Me
    @State private var game = CodeBreakerView.makeGame()
    @State private var selection = 0
    @State private var restarting = false
    @State private var hidesMostRecentMarkers = false
    
    static func makeGame() -> CodeBreaker {
        let pegChoices: [Peg] = Bool.random()
            ? ["brown", "yellow", "orange", "black"]
            : ["😀", "🥳", "😎", "🤪"]
        return CodeBreaker(pegChoices: pegChoices, pegCount: Int.random(in: 3...6))
    }
    
    // MARK: - Body
    var body: some View {
        VStack {
            Button("Restart", systemImage: "arrow.circle.path", action: restart)
            CodeView(code: game.masterCode)
            ScrollView {
                if !game.isOver || restarting {
                    CodeView(code: game.guess, selection: $selection) {
                        Button("Guess", action: guess)
                            .flexibleSystemFont()
                    }
                    .animation(nil, value: game.attempts.count)
                    .opacity(restarting ? 0 : 1)
                }
                ForEach(game.attempts.indices.reversed(), id: \.self) { index in
                    CodeView(code: game.attempts[index]) {
                        let showMarkers = !hidesMostRecentMarkers || index != game.attempts.count - 1
                        if showMarkers, let matches = game.attempts[index].matches {
                            MatchMarkers(matches: matches)
                        }
                    }
                    .transition(.attempt(game.isOver))
                }
            }
            if !game.isOver {
                PegChooser(choices: game.pegChoices, onChoose: changePegAtSelection)
                    .transition(.pegChooser)
            }
        }
        .padding()
    }
    
    func changePegAtSelection(to peg: Peg) {
        game.setGuessPeg(peg, at: selection)
        selection = (selection + 1) % game.pegCount
    }
    
    func guess() {
        withAnimation(.guess) {
            let attemptCount = game.attempts.count
            game.attemptGuess()
            selection = 0
            // hide the markers of the new attempt until it has landed
            hidesMostRecentMarkers = game.attempts.count > attemptCount
        } completion: {
            withAnimation(.guess) {
                hidesMostRecentMarkers = false
            }
        }
    }
    
    func restart() {
        // step 1: bring the (invisible) guess back, so the attempts do not slide under it
        withAnimation(.restart) {
            restarting = true
        } completion: {
            // step 2: the real restart
            withAnimation(.restart) {
                game = CodeBreakerView.makeGame()
                selection = 0
                restarting = false
            }
        }
    }
}

#Preview {
    CodeBreakerView()
}
