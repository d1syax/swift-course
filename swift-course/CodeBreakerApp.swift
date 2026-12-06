//
//  swift_courseApp.swift
//  swift-course
//
//  Created by mac on 11.11.2026.
//

import SwiftUI
import SwiftData

@main
struct CodeBreakerApp: App {
    var body: some Scene {
        WindowGroup {
            GameChooser()
                .modelContainer(for: CodeBreaker.self)
        }
    }
}
