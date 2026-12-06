//
//  PegView.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/16/25.
//

import SwiftUI

struct PegView: View {
    // MARK: Data In
    @Environment(\.settings) var settings
    let peg: Peg
    var match: Match? = nil
    
    // MARK: - Body
    
    var body: some View {
        pegShape
            .fill(fillColor)
            .overlay { pegShape.stroke() }
            .overlay {
                if peg != Code.missingPeg {
                    Text(peg)
                        .font(.system(size: 120))
                        .minimumScaleFactor(9/120)
                }
            }
            .contentShape(pegShape)
            .aspectRatio(1, contentMode: .fit)
    }
    
    var pegShape: AnyShape {
        switch settings.pegShape {
        case .circle: AnyShape(Circle())
        case .roundedRectangle: AnyShape(RoundedRectangle(cornerRadius: 10))
        }
    }
    
    var fillColor: Color {
        switch match {
        case .exact: return settings.exactMatchColor
        case .inexact: return settings.inexactMatchColor
        case .nomatch: return settings.noMatchColor
        case nil: return .clear
        }
    }
}

#Preview {
    PegView(peg: "A")
        .padding()
}
