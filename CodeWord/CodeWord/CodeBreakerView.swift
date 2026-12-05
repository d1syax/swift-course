//
//  CodeBreakerView.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 3/31/25.
//

import SwiftUI

struct CodeBreakerView: View {
    // MARK: Data In
    @Environment(\.words) var words
    
    // MARK: Data Owned by Me
    @State private var game = CodeBreakerView.makeGame()
    @State private var selection: Int = 0
    @State private var checker = UITextChecker()
    @State private var restarting = false

    static func makeGame() -> CodeBreaker {
        CodeBreaker(wordLength: Int.random(in: 3...6))
    }

    func masterWord(length: Int) -> String {
        words.random(length: length) ?? placeholders[length] ?? "ERROR"
    }
    let placeholders = [3: "ART", 4: "WAIT", 5: "AWAIT", 6: "LOADED"]
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            restartButton
            view(for: game.masterCode)
            ScrollView {
                if !game.isOver || restarting {
                    view(for: game.guess)
                        .animation(nil, value: game.attempts.count)
                        .opacity(restarting ? 0 : 1)
                }
                ForEach(game.attempts.indices.reversed(), id: \.self) { index in
                    view(for: game.attempts[index])
                        .transition(.attempt(game.isOver))
                }
            }
            if !game.isOver {
                PegChooser(choices: game.pegChoices, onChoose: changePegAtSelection)
                    .transition(.keyboard)
            }
        }
        .padding()
        .onChange(of: words.count, initial: true) {
            if game.attempts.isEmpty { // don't disrupt a game in progress
                game.masterCode.word = masterWord(length: game.masterCode.pegs.count)
            }
        }
    }
    
    var isGuessValid: Bool {
        game.guess.pegs.allSatisfy { $0 != Code.missingPeg }
            && !game.attempts.contains { $0.pegs == game.guess.pegs }
            && checker.isAWord(game.guess.word.lowercased())
    }
    
    var guessButton: some View {
        Button("Guess", action: guess)
            .disabled(!isGuessValid)
            .flexibleSystemFont()
    }
    
    var restartButton: some View {
        Button("Restart", systemImage: "arrow.circle.path", action: restart)
    }
    
    func changePegAtSelection(to peg: Peg) {
        game.setGuessPeg(peg, at: selection)
        selection = (selection + 1) % game.masterCode.pegs.count
    }
    
    func guess() {
        withAnimation(.guess) {
            game.attemptGuess()
            selection = 0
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
                game.masterCode.word = masterWord(length: game.masterCode.pegs.count)
                selection = 0
                restarting = false
            }
        }
    }
    
    func view(for code: Code) -> some View {
        HStack {
            CodeView(code: code, selection: $selection)
            Color.clear.aspectRatio(1, contentMode: .fit)
                .overlay {
                    if code.kind == .guess {
                        guessButton
                    }
                }
        }
    }
}

#Preview {
    CodeBreakerView()
}
