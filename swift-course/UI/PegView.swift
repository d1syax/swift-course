//
//  PegView.swift
//  swift-course
//

import SwiftUI

struct PegView: View {
    // MARK: Data In
    let peg: Peg
    
    // MARK: - Body
    let pegShape = Diamond()  // was RoundedRectangle(cornerRadius: 10)
    
    var body: some View {
        pegShape
            .foregroundStyle(Color(name: peg) ?? .clear)
            .overlay {
                if Color(name: peg) == nil {
                    Text(peg)
                        .font(.system(size: 120))
                        .minimumScaleFactor(9/120)
                }
            }
            .contentShape(pegShape)
            .aspectRatio(1, contentMode: .fit)
    }
}

#Preview {
    HStack {
        PegView(peg: "blue")
        PegView(peg: "clear")
        PegView(peg: "😎")
    }
    .padding()
}
