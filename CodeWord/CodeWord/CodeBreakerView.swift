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
    
    // MARK: Data Shared with Me
    let game: CodeBreaker
    
    // MARK: Data Owned by Me
    @State private var selection: Int = 0
    @State private var checker = UITextChecker()
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            view(for: game.masterCode)
            ScrollView {
                if !game.isOver {
                    VStack {
                        view(for: game.guess)
                        if let guessProblem {
                            Text(guessProblem)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .animation(nil, value: game.attempts.count)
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
            refreshMasterWord()
        }
        .onChange(of: game) {
            refreshMasterWord()
            selection = 0
        }
    }
    
    // the words may have been loaded after the game was created
    func refreshMasterWord() {
        if game.attempts.isEmpty { // don't disrupt a game in progress
            game.masterCode.word = words.randomWord(length: game.pegCount)
        }
    }
    
    var isGuessFilled: Bool {
        game.guess.pegs.allSatisfy { $0 != Code.missingPeg }
    }
    
    // why the Guess button is disabled, only for a fully typed guess
    var guessProblem: String? {
        guard isGuessFilled else { return nil }
        if game.attempts.contains(where: { $0.pegs == game.guess.pegs }) {
            return "Already tried"
        }
        if !checker.isAWord(game.guess.word.lowercased()) {
            return "Not a word"
        }
        return nil
    }
    
    var isGuessValid: Bool {
        isGuessFilled && guessProblem == nil
    }
    
    var guessButton: some View {
        Button("Guess", action: guess)
            .disabled(!isGuessValid)
            .flexibleSystemFont()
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

#Preview(traits: .swiftData) {
    NavigationStack {
        CodeBreakerView(game: CodeBreaker(masterWord: "SWIFT"))
    }
}
