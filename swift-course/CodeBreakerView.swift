//
//  CodeBreakerView.swift
//  swift-course
//
//  Created by mac on 11.11.2026.
//

import SwiftUI

struct CodeBreakerView: View {
    static func makeGame() -> CodeBreaker {
        let pegChoices: [Peg] = Bool.random()
            ? ["brown", "yellow", "orange", "black"]
            : ["😀", "🥳", "😎", "🤪"]
        return CodeBreaker(pegChoices: pegChoices, pegCount: Int.random(in: 3...6))
    }
    
    @State var game = CodeBreakerView.makeGame()
    
    var body: some View {
        VStack {
            view(for: game.masterCode)
            ScrollView {
                view(for: game.guess)
                ForEach(game.attempts.indices.reversed(), id: \.self) { index in
                    view(for: game.attempts[index])
                }
            }
            restartButton
        }
        .padding()
    }
    
    var guessButton: some View {
        Button("Guess") {
            withAnimation {
                game.attemptGuess()
            }
        }
        .font(.system(size: 80))
        .minimumScaleFactor(0.1)
    }
    
    var restartButton: some View {
        Button("Restart") {
            withAnimation {
                game = CodeBreakerView.makeGame()
            }
        }
    }
    
    func view(for code: Code) -> some View {
        HStack {
            ForEach(code.pegs.indices, id: \.self) { index in
                let peg = code.pegs[index]
                RoundedRectangle(cornerRadius: 10)
                    .foregroundStyle(Color(name: peg) ?? .clear)
                    .overlay {
                        if peg == Code.missingPeg {
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color.gray)
                        }
                    }
                    .overlay {
                        if Color(name: peg) == nil {
                            Text(peg)
                                .font(.system(size: 120))
                                .minimumScaleFactor(9/120)
                        }
                    }
                    .contentShape(Rectangle())
                    .aspectRatio(1, contentMode: .fit)
                    .onTapGesture {
                        if code.kind == .guess {
                            game.changeGuessPeg(at: index)
                        }
                    }
            }
            Rectangle()
                .foregroundStyle(Color.clear)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let matches = code.matches {
                        MatchMarkers(matches: matches)
                    } else {
                        if code.kind == .guess {
                            guessButton
                        }
                    }
                }
        }
    }
}

extension Color {
    init?(name: String) {
        switch name {
        case "red": self = .red
        case "green": self = .green
        case "blue": self = .blue
        case "yellow": self = .yellow
        case "brown": self = .brown
        case "orange": self = .orange
        case "black": self = .black
        case "clear": self = .clear
        default: return nil
        }
    }
}

#Preview {
    CodeBreakerView()
}
