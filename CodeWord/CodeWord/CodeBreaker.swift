//
//  CodeBreaker.swift
//  CodeWord
//
//  Created by CS193p Instructor on 4/9/25.
//

import Foundation
import SwiftData

typealias Peg = String

@Model class CodeBreaker {
    @Relationship(deleteRule: .cascade) var masterCode: Code
    @Relationship(deleteRule: .cascade) var guess: Code
    @Relationship(deleteRule: .cascade) var _attempts: [Code] = []
    var pegChoices: [Peg]
    var lastActivity: Date = Date.now
    var isOver = false
    
    var attempts: [Code] {
        get { _attempts.sorted { $0.timestamp < $1.timestamp } }
        set { _attempts = newValue }
    }
    
    init(masterWord: String, pegChoices: [Peg] = "QWERTYUIOPASDFGHJKLZXCVBNM".map { String($0) }) {
        self.pegChoices = pegChoices
        masterCode = Code(kind: .master(isHidden: true), word: masterWord)
        guess = Code(kind: .guess, pegCount: masterWord.count)
    }
    
    var pegCount: Int {
        masterCode.word.count
    }
    
    func attemptGuess() {
        let attempt = Code(kind: .attempt(guess.match(against: masterCode)), word: guess.word)
        attempts.append(attempt)
        lastActivity = .now
        guess.reset()
        if attempt.word == masterCode.word {
            isOver = true
            masterCode.kind = .master(isHidden: false)
        }
    }
    
    func setGuessPeg(_ peg: Peg, at index: Int) {
        guard guess.pegs.indices.contains(index) else { return }
        guess.pegs[index] = peg
    }
}

extension Words {
    func randomWord(length: Int) -> String {
        random(length: length) ?? Words.placeholders[length] ?? "ERROR"
    }
    
    private static let placeholders = [3: "ART", 4: "WAIT", 5: "AWAIT", 6: "LOADED"]
}
