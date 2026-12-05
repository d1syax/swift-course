//
//  UIExtensions.swift
//  swift-course
//

import SwiftUI

// MARK: Animation constants

extension Animation {
    static let codeBreaker = Animation.default
    static let guess = codeBreaker
    static let restart = codeBreaker
    static let selection = codeBreaker
}

extension AnyTransition {
    static let pegChooser = AnyTransition.offset(x: 0, y: 200)
    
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
    init?(name: String) {
        switch name {
        case "red": self = .red
        case "green": self = .green
        case "blue": self = .blue
        case "yellow": self = .yellow
        case "brown": self = .brown
        case "orange": self = .orange
        case "black": self = .black
        case "clear": self = .clear
        default: return nil
        }
    }
    
    static func gray(_ brightness: CGFloat) -> Color {
        Color(hue: 148/360, saturation: 0, brightness: brightness)
    }
}
