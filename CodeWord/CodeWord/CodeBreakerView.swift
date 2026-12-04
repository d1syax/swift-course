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
            view(for: game.masterCode)
            ScrollView {
                if !game.isOver {
                    view(for: game.guess)
                }
                ForEach(game.attempts.indices.reversed(), id: \.self) { index in
                    view(for: game.attempts[index])
                }
            }
            PegChooser(choices: game.pegChoices) { peg in
                game.setGuessPeg(peg, at: selection)
                selection = (selection + 1) % game.masterCode.pegs.count
            }
            restartButton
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
        Button("Guess") {
            withAnimation {
                game.attemptGuess()
                selection = 0
            }
        }
        .disabled(!isGuessValid)
        .font(.system(size: GuessButton.maximumFontSize))
        .minimumScaleFactor(GuessButton.scaleFactor)
    }
    
    var restartButton: some View {
        Button("Restart") {
            withAnimation {
                game = CodeBreakerView.makeGame()
                game.masterCode.word = masterWord(length: game.masterCode.pegs.count)
                selection = 0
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
    
    struct GuessButton {
        static let minimumFontSize: CGFloat = 8
        static let maximumFontSize: CGFloat = 80
        static let scaleFactor = minimumFontSize / maximumFontSize
    }
}

extension Color {
    static func gray(_ brightness: CGFloat) -> Color {
        return Color(hue: 148/360, saturation: 0, brightness: brightness)
    }
}

#Preview {
    CodeBreakerView()
}
