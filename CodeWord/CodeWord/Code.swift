//
//  Code.swift
//  CodeWord
//
//  Created by CS193p Instructor on 4/16/25.
//

import Foundation
import SwiftData

@Model class Code {
    var _kind: String = Kind.unknown.description
    var word: String
    var timestamp = Date.now
    
    var kind: Kind {
        get { Kind(_kind) }
        set { _kind = newValue.description }
    }
    
    var pegs: [Peg] {
        get { word.map { String($0) } }
        set { word = newValue.joined() }
    }
    
    init(kind: Kind, word: String) {
        self.word = word
        self.kind = kind
    }
    
    convenience init(kind: Kind, pegCount: Int) {
        self.init(kind: kind, word: String(repeating: Code.missingPeg, count: pegCount))
    }
    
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
