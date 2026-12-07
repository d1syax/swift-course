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
@Model final class CodeBreaker {
    var name: String
    // cascade: deleting a game deletes its Codes from the Codes table
    @Relationship(deleteRule: .cascade) var masterCode: Code
    @Relationship(deleteRule: .cascade) var guess: Code
    @Relationship(deleteRule: .cascade, inverse: \Code.game) var _attempts: [Code] = []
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
    
    // Codable starts from an empty game and then fills it
    init() {
        name = ""
        pegChoices = []
        masterCode = Code()
        guess = Code()
    }
    
    init(name: String, pegChoices: [Peg] = ["red", "green", "blue", "yellow"], pegCount: Int = 4) {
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

// MARK: Codable

// startTime is @Transient, so it isn't saved. Only name, pegChoices and masterCode must be in the JSON
extension CodeBreaker: Codable {
    enum CodingKeys: CodingKey {
        case name, pegChoices, masterCode, guess, attempts, elapsedTime, endTime, lastAttemptDate, isOver
    }
    
    convenience init(from decoder: Decoder) throws {
        self.init()
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        pegChoices = try container.decode([Peg].self, forKey: .pegChoices)
        masterCode = try container.decode(Code.self, forKey: .masterCode)
        if case .unknown = masterCode.kind {
            masterCode.kind = .master(isHidden: true)
        }
        guess = try container.decodeIfPresent(Code.self, forKey: .guess) ?? Code(kind: .guess, pegCount: masterCode.pegs.count)
        _attempts = try container.decodeIfPresent([Code].self, forKey: .attempts) ?? []
        elapsedTime = try container.decodeIfPresent(TimeInterval.self, forKey: .elapsedTime) ?? 0
        endTime = try container.decodeIfPresent(Date.self, forKey: .endTime)
        lastAttemptDate = try container.decodeIfPresent(Date.self, forKey: .lastAttemptDate) ?? .now
        isOver = try container.decodeIfPresent(Bool.self, forKey: .isOver) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(pegChoices, forKey: .pegChoices)
        try container.encode(masterCode, forKey: .masterCode)
        try container.encode(guess, forKey: .guess)
        try container.encode(_attempts, forKey: .attempts)
        try container.encode(elapsedTime, forKey: .elapsedTime)
        try container.encode(endTime, forKey: .endTime)
        try container.encode(lastAttemptDate, forKey: .lastAttemptDate)
        try container.encode(isOver, forKey: .isOver)
    }
}
