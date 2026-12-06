//
//  Code.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/16/25.
//

import Foundation
import SwiftData

@Model class Code {
    // SwiftData can't store an enum with associated data, so the real var is a String
    var _kind: String = Kind.unknown.description
    // the pegs are letters of a word, stored as one String so the database can search it
    var word: String
    // arrays of @Model come back unordered, so the game sorts its attempts by this
    var timestamp = Date.now
    
    // the rest of the code still sees a Kind
    var kind: Kind {
        get { Kind(_kind) }
        set { _kind = newValue.description }
    }
    
    // the rest of the code still sees an array of pegs
    var pegs: [Peg] {
        get { word.map { String($0) } }
        set { word = newValue.joined() }
    }
    
    // word first: self.kind is computed, all stored vars must be set before using it
    init(kind: Kind, word: String) {
        self.word = word
        self.kind = kind
    }
    
    convenience init(kind: Kind, pegCount: Int) {
        self.init(kind: kind, word: String(repeating: Code.missingPeg, count: pegCount))
    }
    
    // not "": a word of missing pegs must still have its length
    static let missingPeg: Peg = "_"
    
    var isHidden: Bool {
        switch kind {
        case .master(let isHidden): return isHidden
        default: return false
        }
    }
    
    func reset() {
        word = String(repeating: Code.missingPeg, count: word.count)
    }
    
    var matches: [Match]? {
        switch kind {
        case .attempt(let matches): return matches
        default: return nil
        }
    }
    
    func match(against otherCode: Code) -> [Match] {
        var pegsToMatch = otherCode.pegs
        
        let backwardsExactMatches = pegs.indices.reversed().map { index in
            if pegsToMatch.count > index, pegsToMatch[index] == pegs[index] {
                pegsToMatch.remove(at: index)
                return Match.exact
            } else {
                return .nomatch
            }
        }
        let exactMatches = Array(backwardsExactMatches.reversed())
        return pegs.indices.map { index in
            if exactMatches[index] != .exact, let matchIndex = pegsToMatch.firstIndex(of: pegs[index]) {
                pegsToMatch.remove(at: matchIndex)
                return .inexact
            } else {
                return exactMatches[index]
            }
        }
    }
}

// Kind to and from a String (from ChatGPT, as in lecture)
enum Kind: Equatable, CustomStringConvertible {
    case master(isHidden: Bool)
    case guess
    case attempt([Match])
    case unknown
    
    var description: String {
        switch self {
        case .master(let isHidden):
            return "master(\(isHidden))"
        case .guess:
            return "guess"
        case .attempt(let matches):
            let matchStr = matches.map { $0.rawValue }.joined(separator: ",")
            return "attempt(\(matchStr))"
        case .unknown:
            return "unknown"
        }
    }
    
    // not failable: anything unreadable is .unknown
    init(_ string: String) {
        if string == "guess" {
            self = .guess
        } else if string == "master(true)" {
            self = .master(isHidden: true)
        } else if string == "master(false)" {
            self = .master(isHidden: false)
        } else if string.hasPrefix("attempt("), string.hasSuffix(")") {
            let inner = String(string.dropFirst("attempt(".count).dropLast())
            self = .attempt(inner.split(separator: ",").compactMap { Match(rawValue: String($0)) })
        } else {
            self = .unknown
        }
    }
}
