//
//  CodeWordApp.swift
//  CodeWord
//

import SwiftUI
import SwiftData

@main
struct CodeWordApp: App {
    var body: some Scene {
        WindowGroup {
            GameChooser()
                .modelContainer(for: CodeBreaker.self)
        }
    }
}
