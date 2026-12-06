//
//  UIExtensions.swift
//  CodeWord
//

import SwiftUI
import SwiftData

// MARK: Animation constants

extension Animation {
    static let codeWord = Animation.default
    static let guess = codeWord
    static let selection = codeWord
}

extension AnyTransition {
    // the keyboard slides off the bottom of the screen (the safe area would stop .move(edge: .bottom))
    static let keyboard = AnyTransition.offset(x: 0, y: 300)
    
    // attempts come down from the guess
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

// MARK: Preview with a database

// a #Preview isn't a View, so it can't have .modelContainer(). A preview trait wraps it instead:
// #Preview(traits: .swiftData) { ... }
struct SwiftDataPreview: PreviewModifier {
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
