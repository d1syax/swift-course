//
//  CodeView.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/16/25.
//

import SwiftUI

struct CodeView: View {
    // MARK: Data In
    let code: Code
    
    // MARK: Data Shared with Me
    @Binding var selection: Int
    
    // MARK: Data Owned by Me
    @Namespace private var selectionNamespace
    
    // MARK: - Body
    
    var body: some View {
        ForEach(code.pegs.indices, id: \.self) { index in
            PegView(peg: code.pegs[index], match: code.matches?[index])
                .padding(Selection.border)
                .background {
                    // selection background
                    // Group is the always-on-screen container that the animation needs
                    Group {
                        if selection == index, code.kind == .guess {
                            Selection.shape
                                .foregroundStyle(Selection.color)
                                .matchedGeometryEffect(id: "selection", in: selectionNamespace)
                        }
                    }
                    .animation(.selection, value: selection)
                }
                .overlay {
                    // hidden code obscuring, never animated while hidden
                    Selection.shape
                        .foregroundStyle(code.isHidden ? Color.gray : .clear)
                        .transaction { transaction in
                            if code.isHidden {
                                transaction.animation = nil
                            }
                        }
                }
                .onTapGesture {
                    if code.kind == .guess {
                        selection = index
                    }
                }
        }
    }
    
    struct Selection {
        static let border: CGFloat = 5
        static let cornerRadius: CGFloat = 10
        static let color: Color = Color.gray(0.85)
        static let shape = RoundedRectangle(cornerRadius: cornerRadius)
    }
}

//#Preview {
//    CodeView()
//}
