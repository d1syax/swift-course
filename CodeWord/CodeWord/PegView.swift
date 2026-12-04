//
//  PegView.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/16/25.
//

import SwiftUI

struct PegView: View {
    // MARK: Data In
    let peg: Peg
    var match: Match? = nil
    
    // MARK: - Body
    let pegShape = Circle()
    
    var body: some View {
        pegShape
            .fill(fillColor)
            .overlay { pegShape.stroke() }
            .overlay {
                Text(peg)
                    .font(.system(size: 120))
                    .minimumScaleFactor(9/120)
            }
            .contentShape(pegShape)
            .aspectRatio(1, contentMode: .fit)
    }
    
    var fillColor: Color {
        switch match {
        case .exact: return .green
        case .inexact: return .yellow
        case .nomatch: return .gray
        case nil: return .clear
        }
    }
}

#Preview {
    PegView(peg: "A")
        .padding()
}
