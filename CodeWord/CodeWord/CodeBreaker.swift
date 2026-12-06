//
//  CodeBreaker.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/9/25.
//

import Foundation
import Observation

typealias Peg = String

@Observable class CodeBreaker {
    var masterCode: Code
    var guess: Code
    var attempts: [Code] = []  // the most recent attempt is last
    let pegChoices: [Peg]
    var lastActivity: Date = .now  // creation, then the most recent attempt (the List is sorted by it)
    
    init(masterWord: String, pegChoices: [Peg] = "QWERTYUIOPASDFGHJKLZXCVBNM".map { String($0) }) {
        self.pegChoices = pegChoices
        masterCode = Code(kind: .master(isHidden: true), pegCount: masterWord.count)
        guess = Code(kind: .guess, pegCount: masterWord.count)
        masterCode.word = masterWord
    }
    
    var pegCount: Int {
        masterCode.pegs.count
    }
    
    var isOver: Bool {
        attempts.last?.pegs == masterCode.pegs
    }
    
    func attemptGuess() {
        var attempt = guess
        attempt.kind = .attempt(guess.match(against: masterCode))
        attempts.append(attempt)
        lastActivity = .now
        guess.reset()
        if isOver {
            masterCode.kind = .master(isHidden: false)
        }
    }
    
    func setGuessPeg(_ peg: Peg, at index: Int) {
        guard guess.pegs.indices.contains(index) else { return }
        guess.pegs[index] = peg
    }
}

// a class knows its identity (the pointer), so == and hash use only the id
extension CodeBreaker: Identifiable, Hashable {
    static func == (lhs: CodeBreaker, rhs: CodeBreaker) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

extension Words {
    // the list of words is loaded from the internet, until then we use a fixed word
    func randomWord(length: Int) -> String {
        random(length: length) ?? Words.placeholders[length] ?? "ERROR"
    }
    
    private static let placeholders = [3: "ART", 4: "WAIT", 5: "AWAIT", 6: "LOADED"]
}
