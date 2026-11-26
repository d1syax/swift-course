// xcode: set sdk=iOS

//
//  MatchMarkers.swift
//  swift-course
//
//  Created by mac on 23.11.2026.
//

import SwiftUI


enum Match {
    case nomatch
    case exact
    case inexact
}

struct MatchMarkers: View {
    var matches: [Match]
    
    var body: some View {
        HStack {
            VStack {
                matchMarker(peg: 0)
                matchMarker(peg: 1)
            }
            VStack {
                matchMarker(peg: 2)
                matchMarker(peg: 3)
            }
            if matches.count > 4 {
                VStack {
                    matchMarker(peg: 4)
                    matchMarker(peg: 5)
                }
            }
        }
    }
    
    func matchMarker(peg: Int) -> some View {
        let exactCount: Int = matches.count(where: { match in match == .exact })
        let foundCount: Int = matches.count(where: { match in match != .nomatch })
        return Circle()
            .fill(exactCount > peg ? Color.primary : Color.clear)
            .strokeBorder(foundCount > peg ? Color.primary : Color.clear, lineWidth: 2).aspectRatio(1, contentMode: .fit)
    }
}

struct MatchMarkersPreview: View {
    let matches: [Match]

    var body: some View {
        HStack {
            ForEach(matches.indices, id: \.self) { _ in
                Circle()
            }
            MatchMarkers(matches: matches)
        }
        .padding()
    }
}

#Preview {
    VStack {
        MatchMarkersPreview(matches: [.exact, .inexact, .nomatch])
        MatchMarkersPreview(matches: [.exact, .nomatch, .nomatch])
        MatchMarkersPreview(matches: [.exact, .inexact, .exact, .inexact])
        MatchMarkersPreview(matches: [.inexact, .inexact, .exact, .nomatch, .exact])
        MatchMarkersPreview(matches: [.exact, .exact, .inexact, .inexact, .nomatch, .nomatch])
    }
}
