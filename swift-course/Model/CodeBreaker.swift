//
//  CodeBreaker.swift
//  swift-course
//
//  Created by mac on 28.11.2026.
//

import Foundation
import Observation

typealias Peg = String

@Observable class CodeBreaker {
    var name: String
    var masterCode: Code
    var guess: Code
    var attempts: [Code] = []  // the most recent attempt is first
    var pegChoices: [Peg]
    var startTime: Date?  // nil while the timer is paused
    var endTime: Date?
    var elapsedTime: TimeInterval = 0  // time collected before the current start
    
    init(name: String = "Code Breaker", pegChoices: [Peg] = ["red", "green", "blue", "yellow"], pegCount: Int = 4) {
        self.name = name
        self.pegChoices = pegChoices
        masterCode = Code(kind: .master(isHidden: true), pegCount: pegCount)
        guess = Code(kind: .guess, pegCount: pegCount)
        masterCode.randomize(from: pegChoices)
    }
    
    var pegCount: Int {
        masterCode.pegs.count
    }
    
    var isOver: Bool {
        attempts.first?.pegs == masterCode.pegs
    }
    
    func startTimer() {
        if startTime == nil, !isOver {
            startTime = .now
        }
    }
    
    func pauseTimer() {
        if let startTime {
            elapsedTime += Date.now.timeIntervalSince(startTime)
        }
        startTime = nil
    }
    
    func restart() {
        masterCode.kind = .master(isHidden: true)
        masterCode.randomize(from: pegChoices)
        guess.reset()
        attempts.removeAll()
        startTime = .now
        endTime = nil
        elapsedTime = 0
    }
    
    func attemptGuess() {
        if guess.pegs.allSatisfy({ $0 == Code.missingPeg }) { return }
        // attempts must be unique, their pegs are their identity
        if attempts.contains(where: { $0.pegs == guess.pegs }) { return }
        var attempt = guess
        attempt.kind = .attempt(guess.match(against: masterCode))
        attempts.insert(attempt, at: 0)
        guess.reset()
        if isOver {
            endTime = .now
            masterCode.kind = .master(isHidden: false)
            pauseTimer()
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
