//
//  PegChooser.swift
//  CodeBreaker
//
//  Created by CS193p Instructor on 4/16/25.
//

import SwiftUI

struct PegChooser: View {
    // MARK: Data In
    let choices: [Peg]
    
    // MARK: Data Out Function
    var onChoose: ((Peg) -> Void)?
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geometry in
            let keyWidth = geometry.size.width / CGFloat(Keyboard.keysInWidestRow)
            VStack(spacing: 0) {
                ForEach(Keyboard.rows, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(keys(in: row), id: \.self) { peg in
                            key(for: peg, width: keyWidth)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .aspectRatio(Keyboard.aspectRatio, contentMode: .fit)
    }
    
    func keys(in row: String) -> [Peg] {
        row.map { String($0) }.filter { choices.contains($0) }
    }
    
    func key(for peg: Peg, width: CGFloat) -> some View {
        Button {
            onChoose?(peg)
        } label: {
            Text(peg)
                .font(.system(size: 80))
                .minimumScaleFactor(0.1)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Keyboard.keyShape.fill(Color.gray(0.85)))
                .padding(Keyboard.gap)
                .frame(width: width, height: width / Keyboard.keyAspectRatio)
        }
    }
    
    // MARK: Constants
    struct Keyboard {
        static let rows = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]
        static let keysInWidestRow = 10
        static let keyAspectRatio: CGFloat = 0.75
        static let aspectRatio = CGFloat(keysInWidestRow) * keyAspectRatio / CGFloat(rows.count)
        static let gap: CGFloat = 2
        static let keyShape = RoundedRectangle(cornerRadius: 6)
    }
}

#Preview {
    PegChooser(choices: "QWERTYUIOPASDFGHJKLZXCVBNM".map { String($0) }) { peg in
        print("chose \(peg)")
    }
    .padding()
}
