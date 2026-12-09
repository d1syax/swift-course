//
//  Code.swift
//  swift-course
//

import Foundation
import SwiftData

@Model final class Code {
    var _kind: String = Kind.unknown.description
    var pegs: [Peg]
    var timestamp = Date.now
    var game: CodeBreaker?
    
    var kind: Kind {
        get { Kind(_kind) }
        set { _kind = newValue.description }
    }
    
    init() {
        pegs = []
    }
    
    init(kind: Kind, pegs: [Peg]) {
        self.pegs = pegs
        self.kind = kind
    }
    
    convenience init(kind: Kind, pegCount: Int) {
        self.init(kind: kind, pegs: Array(repeating: Code.missingPeg, count: pegCount))
    }
    
    static let missingPeg: Peg = "clear"
    
    func randomize(from pegChoices: [Peg]) {
        for index in pegs.indices {
            pegs[index] = pegChoices.randomElement() ?? Code.missingPeg
        }
    }
    
    func reset() {
        pegs = Array(repeating: Code.missingPeg, count: pegs.count)
    }
    
    var isHidden: Bool {
        switch kind {
        case .master(let isHidden): return isHidden
        default: return false
        }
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

enum Match: String {
    case nomatch
    case exact
    case inexact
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
            return
        }
        if string == "unknown" {
            self = .unknown
            return
        }
        if string.hasPrefix("master("), string.hasSuffix(")") {
            let inner = String(string.dropFirst("master(".count).dropLast())
            switch inner {
            case "true":
                self = .master(isHidden: true)
                return
            case "false":
                self = .master(isHidden: false)
                return
            default:
                break
            }
        }
        if string.hasPrefix("attempt("), string.hasSuffix(")") {
            let inner = String(string.dropFirst("attempt(".count).dropLast())
            let matches = inner.split(separator: ",").compactMap { Match(rawValue: String($0)) }
            self = .attempt(matches)
            return
        }
        self = .unknown
    }
}

// MARK: Codable

extension Code: Codable {
    enum CodingKeys: CodingKey {
        case kind, pegs, timestamp
    }
    
    convenience init(from decoder: Decoder) throws {
        self.init()
        let container = try decoder.container(keyedBy: CodingKeys.self)
        pegs = try container.decode([Peg].self, forKey: .pegs)
        if let kindString = try container.decodeIfPresent(String.self, forKey: .kind) {
            kind = Kind(kindString)
        }
        timestamp = try container.decodeIfPresent(Date.self, forKey: .timestamp) ?? .now
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(_kind, forKey: .kind)
        try container.encode(pegs, forKey: .pegs)
        try container.encode(timestamp, forKey: .timestamp)
    }
}
