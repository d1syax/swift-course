//
//  UIExtensions.swift
//  swift-course
//

import SwiftUI
import SwiftData

// MARK: Animation constants

extension Animation {
    static let codeBreaker = Animation.bouncy
    static let guess = codeBreaker
    static let restart = codeBreaker
    static let selection = codeBreaker
}

extension AnyTransition {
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
        case "indigo": self = .indigo
        case "cyan": self = .cyan
        case "black": self = .black
        case "clear": self = .clear
        default: return nil
        }
    }
    
    static func gray(_ brightness: CGFloat) -> Color {
        Color(hue: 148/360, saturation: 0, brightness: brightness)
    }
}

// MARK: Shapes

// a Shape only draws a path inside the rect it is given
struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

#Preview("Diamond") {
    Diamond()
        .fill(.orange)
        .aspectRatio(1, contentMode: .fit)
        .padding()
}

// MARK: Preview with a database

// a #Preview isn't a View, so it can't have .modelContainer(). A preview trait wraps it instead:
// #Preview(traits: .swiftData) { ... }
struct SwiftDataPreview: PreviewModifier {
    // shared by the previews, made once. Can throw, so the do-catch is not needed
    static func makeSharedContext() async throws -> ModelContainer {
        // in memory only: previews restart all the time, nothing should go to the disk
        try ModelContainer(
            for: CodeBreaker.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }
    
    func body(content: Content, context: ModelContainer) -> some View {
        content.modelContainer(context)
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    @MainActor static var swiftData: Self = .modifier(SwiftDataPreview())
}

