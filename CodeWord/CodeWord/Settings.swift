//
//  Settings.swift
//  CodeWord
//

import SwiftUI

// UI settings shared by all Views, like Words (they are not part of the Model)
extension EnvironmentValues {
    @Entry var settings = Settings.shared
}

@Observable
class Settings {
    static let shared = Settings()
    
    var exactMatchColor: Color = .green
    var inexactMatchColor: Color = .yellow
    var noMatchColor: Color = .gray
    var pegShape: PegShape = .circle
    
    enum PegShape: String, CaseIterable, Identifiable {
        case circle = "Circle"
        case roundedRectangle = "Rounded Rectangle"
        
        var id: Self { self }
    }
}
