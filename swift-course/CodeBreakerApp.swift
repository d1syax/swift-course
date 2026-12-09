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
            GeometryReader { geometry in
                GameChooser()
                    .environment(\.sceneFrame, geometry.frame(in: .global))
            }
            .ignoresSafeArea(edges: .all)
            .modelContainer(for: CodeBreaker.self)
        }
    }
}

extension EnvironmentValues {
    @Entry var sceneFrame: CGRect = CGRect(x: 0, y: 0, width: 400, height: 900)
}
