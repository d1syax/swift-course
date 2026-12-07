//
//  GameChooser.swift
//  swift-course
//
//  Created by mac on 5.12.2026.
//

import SwiftUI

struct GameChooser: View {
    // MARK: Data Owned by Me
    @State private var selection: CodeBreaker?
    @State private var sortOption = GameList.SortOption.name
    @State private var searchString = ""
    
    // MARK: - Body
    
    var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            VStack {
                // $sortOption.animation(): the list changes with an animation
                Picker("Sort By", selection: $sortOption.animation(.default)) {
                    ForEach(GameList.SortOption.allCases, id: \.self) { option in
                        Text(option.title)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                GameList(selection: $selection, sortBy: sortOption, nameContains: searchString)
                    .animation(.easeOut, value: searchString)
            }
            .navigationTitle("Code Breaker")
            .searchable(text: $searchString)
        } detail: {
            if let selection {
                CodeBreakerView(game: selection)
                    .navigationTitle(selection.name)
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("Choose a game!")
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview(traits: .swiftData) {
    GameChooser()
}
