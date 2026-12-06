//
//  PegChoicesChooser.swift
//  swift-course
//
//  Created by mac on 6.12.2026.
//

import SwiftUI

struct PegChoicesChooser: View {
    // MARK: Data Shared with Me
    @Binding var pegChoices: [Peg]
    
    // MARK: - Body
    
    var body: some View {
        List {
            ForEach(pegChoices.indices, id: \.self) { index in
                // pegs are Strings (a color name or an emoji), so a TextField instead of a ColorPicker
                HStack {
                    button("", systemImage: "minus.circle", color: .red) {
                        pegChoices.remove(at: index)
                    }
                    TextField("Peg Choice \(index + 1)", text: $pegChoices[index])
                }
            }
            button("Add Peg", systemImage: "plus.circle", color: .green) {
                pegChoices.append("green")
            }
        }
    }
    
    func button(
        _ title: String,
        systemImage: String,
        color: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        HStack {
            Button {
                withAnimation {
                    action()
                }
            } label: {
                Image(systemName: systemImage).tint(color)
            }
            Text(title)
        }
    }
}

#Preview {
    @Previewable @State var pegChoices: [Peg] = ["green", "orange"]
    PegChoicesChooser(pegChoices: $pegChoices)
        .onChange(of: pegChoices) {
            print("pegChoices = \(pegChoices)")
        }
}
