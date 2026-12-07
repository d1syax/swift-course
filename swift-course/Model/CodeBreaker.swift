//
//  CodeBreaker.swift
//  swift-course
//
//  Created by mac on 28.11.2026.
//

import Foundation
import SwiftData

typealias Peg = String

// @Model is already @Observable, it is also Identifiable, Hashable and Equatable for free
@Model class CodeBreaker {
    var name: String
    // cascade: deleting a game deletes its Codes from the Codes table
    @Relationship(deleteRule: .cascade) var masterCode: Code
    @Relationship(deleteRule: .cascade) var guess: Code
    @Relationship(deleteRule: .cascade) var _attempts: [Code] = []
    var pegChoices: [Peg]
    @Transient var startTime: Date?  // nil while the timer is paused, never stored
    var endTime: Date?
    var elapsedTime: TimeInterval = 0  // time collected before the current start
    var lastAttemptDate: Date? = Date.now  // for sorting games by recent
    // stored, not computed: a #Predicate runs in the database, which can't see computed vars
    var isOver = false
    
    // the most recent attempt is first. Sorted here, because the database doesn't keep the order
    var attempts: [Code] {
        get { _attempts.sorted { $0.timestamp > $1.timestamp } }
        set { _attempts = newValue }
    }
    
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
    
    func startTimer() {
        if startTime == nil, !isOver {
            startTime = .now
            elapsedTime += 0.00001  // @Transient startTime doesn't update the UI, so touch a var that does
        }
    }
    
    // called right before the database saves, so the stored elapsedTime is up to date
    func updateElapsedTime() {
        pauseTimer()
        startTimer()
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
        isOver = false
    }
    
    func attemptGuess() {
        if guess.pegs.allSatisfy({ $0 == Code.missingPeg }) { return }
        // attempts must be unique, their pegs are their identity
        if attempts.contains(where: { $0.pegs == guess.pegs }) { return }
        // Code is a class now, `var attempt = guess` would be the same object, so make a real copy
        let attempt = Code(kind: .attempt(guess.match(against: masterCode)), pegs: guess.pegs)
        attempts.insert(attempt, at: 0)
        lastAttemptDate = .now
        guess.reset()
        if attempts.first?.pegs == masterCode.pegs {
            isOver = true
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
