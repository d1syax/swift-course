//
//  GameChooser.swift
//  CodeWord
//

import SwiftUI

struct GameChooser: View {
    // MARK: Data Owned by Me
    @State private var selection: CodeBreaker?
    @State private var filter = GameList.Filter.all
    @State private var searchString = ""
    
    // MARK: - Body
    
    var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            VStack {
                Picker("Show", selection: $filter.animation(.default)) {
                    ForEach(GameList.Filter.allCases, id: \.self) { filter in
                        Text(filter.title)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                GameList(selection: $selection, filter: filter, wordContains: searchString)
            }
            .navigationTitle("Code Word")
            .searchable(text: $searchString)
        } detail: {
            if let selection {
                CodeBreakerView(game: selection)
                    .navigationTitle("\(selection.pegCount) letters")
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("Start a new game with +")
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview(traits: .swiftData) {
    GameChooser()
}
