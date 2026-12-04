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
    
    // MARK: - Body
    let pegShape = Circle()
    
    var body: some View {
        pegShape
            .stroke()
            .overlay {
                Text(peg)
                    .font(.system(size: 120))
                    .minimumScaleFactor(9/120)
            }
            .contentShape(pegShape)
            .aspectRatio(1, contentMode: .fit)
    }
}

#Preview {
    PegView(peg: "A")
        .padding()
}
