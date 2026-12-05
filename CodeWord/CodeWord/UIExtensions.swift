//
//  UIExtensions.swift
//  CodeWord
//

import SwiftUI

// MARK: Animation constants

extension Animation {
    static let codeWord = Animation.default
    static let guess = codeWord
    static let restart = codeWord
    static let selection = codeWord
}

extension AnyTransition {
    // the keyboard slides off the bottom of the screen (the safe area would stop .move(edge: .bottom))
    static let keyboard = AnyTransition.offset(x: 0, y: 300)
    
    // attempts come down from the guess, and fly off to the right on restart
    static func attempt(_ isOver: Bool) -> AnyTransition {
        AnyTransition.asymmetric(
            insertion: isOver ? .opacity : .move(edge: .top),
            removal: .move(edge: .trailing)
        )
    }
}

// MARK: Other UI extensions

extension View {
    func flexibleSystemFont(minimum: CGFloat = 8, maximum: CGFloat = 80) -> some View {
        font(.system(size: maximum))
            .minimumScaleFactor(minimum / maximum)
    }
}

extension Color {
    static func gray(_ brightness: CGFloat) -> Color {
        Color(hue: 148/360, saturation: 0, brightness: brightness)
    }
}
