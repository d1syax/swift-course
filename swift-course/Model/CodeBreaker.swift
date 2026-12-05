//
//  CodeBreaker.swift
//  swift-course
//
//  Created by mac on 28.11.2026.
//

import Foundation

typealias Peg = String

struct CodeBreaker {
    var masterCode: Code
    var guess: Code
    var attempts: [Code] = []
    let pegChoices: [Peg]
    var startTime: Date = .now
    var endTime: Date?
    
    init(pegChoices: [Peg] = ["red", "green", "blue", "yellow"], pegCount: Int = 4) {
        self.pegChoices = pegChoices
        masterCode = Code(kind: .master(isHidden: true), pegCount: pegCount)
        guess = Code(kind: .guess, pegCount: pegCount)
        masterCode.randomize(from: pegChoices)
        print(masterCode)
    }
    
    mutating func attemptGuess() {
        if guess.pegs.allSatisfy({ $0 == Code.missingPeg }) { return }
        if attempts.contains(where: { $0.pegs == guess.pegs }) { return }
        var attempt = guess
        attempt.kind = .attempt(guess.match(against: masterCode))
        attempts.append(attempt)
        guess.reset()
        if isOver {
            endTime = .now
            masterCode.kind = .master(isHidden: false)
        }
    }
    
    mutating func setGuessPeg(_ peg: Peg, at index: Int) {
        guard guess.pegs.indices.contains(index) else { return }
        guess.pegs[index] = peg
    }
    
    var pegCount: Int {
        masterCode.pegs.count
    }
    
    var isOver: Bool {
        attempts.last?.pegs == masterCode.pegs
    }
}
