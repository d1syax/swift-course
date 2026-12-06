//
//  CodeBreaker.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/9/25.
//

import Foundation
import SwiftData

typealias Peg = String

// @Model is already @Observable, Identifiable, Hashable and Equatable
@Model class CodeBreaker {
    // cascade: deleting a game deletes its Codes from the Codes table
    @Relationship(deleteRule: .cascade) var masterCode: Code
    @Relationship(deleteRule: .cascade) var guess: Code
    @Relationship(deleteRule: .cascade) var _attempts: [Code] = []
    var pegChoices: [Peg]
    var lastActivity: Date = Date.now  // creation, then the most recent attempt (the List is sorted by it)
    // stored (not computed from the attempts) so the database can filter on it
    var isOver = false
    
    // the most recent attempt is last. Sorted here, because the database doesn't keep the order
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
        // Code is a class now, so the attempt is a new Code, not a copy of the guess variable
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
    // the list of words is loaded from the internet, until then we use a fixed word
    func randomWord(length: Int) -> String {
        random(length: length) ?? Words.placeholders[length] ?? "ERROR"
    }
    
    private static let placeholders = [3: "ART", 4: "WAIT", 5: "AWAIT", 6: "LOADED"]
}
