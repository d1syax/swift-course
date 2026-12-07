//
//  CodeBreakerView.swift
//  swift-course
//
//  Created by mac on 11.11.2026.
//

import SwiftUI
import SwiftData

struct CodeBreakerView: View {
    // MARK: Data In
    @Environment(\.sceneFrame) var sceneFrame
    @Environment(\.modelContext) private var modelContext
    
    // MARK: Data Shared with Me
    let game: CodeBreaker
    
    // MARK: Data Owned by Me
    @State private var selection = 0
    @State private var restarting = false
    @State private var hidesMostRecentMarkers = false
    
    // MARK: - Body
    var body: some View {
        VStack {
            CodeView(code: game.masterCode)
            ScrollView {
                if !game.isOver {
                    CodeView(code: game.guess, selection: $selection) {
                        Button("Guess", action: guess)
                            .flexibleSystemFont()
                    }
                    .animation(nil, value: game.attempts.count)
                    .opacity(restarting ? 0 : 1)
                }
                ForEach(game.attempts, id: \.pegs) { attempt in
                    CodeView(code: attempt) {
                        let showMarkers = !hidesMostRecentMarkers || attempt.pegs != game.attempts.first?.pegs
                        if showMarkers, let matches = attempt.matches {
                            MatchMarkers(matches: matches)
                        }
                    }
                    .transition(.attempt(game.isOver))
                }
            }
            // GeometryReader is flexible in both directions, so aspectRatio and maxHeight keep it small.
            // It stays on screen, only the chooser inside comes and goes, and slides down to the bottom of the scene
            GeometryReader { geometry in
                if !game.isOver {
                    let offset = sceneFrame.maxY - geometry.frame(in: .global).minY
                    PegChooser(choices: game.pegChoices, onChoose: changePegAtSelection)
                        .transition(.offset(x: 0, y: offset))
                }
            }
            .aspectRatio(CGFloat(game.pegChoices.count), contentMode: .fit)
            .frame(maxHeight: Constants.pegChooserMaxHeight)
        }
        .highPriorityGesture(pegChoosingDial)  // the whole screen is the dial. High priority beats the system gestures of iOS 26
        .trackElapsedTime(in: game)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Restart", systemImage: "arrow.circle.path", action: restart)
            }
            ToolbarItem {
                Button("Save", systemImage: "square.and.arrow.down", action: save)
            }
            ToolbarItem {
                ElapsedTime(startTime: game.startTime, endTime: game.endTime, elapsedTime: game.elapsedTime)
                    .monospaced()
                    .lineLimit(1)
            }
        }
        .padding()
    }
    
    func changePegAtSelection(to peg: Peg) {
        game.setGuessPeg(peg, at: selection)
        selection = (selection + 1) % game.pegCount
    }
    
    // two fingers turn a dial: every 45 degrees is the next peg for the selected place
    var pegChoosingDial: some Gesture {
        RotateGesture()
            .onChanged { value in
                guard !game.isOver, !game.pegChoices.isEmpty else { return }
                let pegChoiceIndex = Int(abs(value.rotation.degrees) / 45) % game.pegChoices.count
                game.setGuessPeg(game.pegChoices[pegChoiceIndex], at: selection)
            }
    }
    
    // writes the game as JSON into the app's Documents folder
    func save() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(game)
            try data.write(to: URL.documentsDirectory.appending(path: "\(game.name).json"))
        } catch {
            print("could not save the game: \(error)")
        }
    }
    
    func guess() {
        withAnimation(.guess) {
            let attemptCount = game.attempts.count
            game.attemptGuess()
            selection = 0
            // @Query lists (attempts count, Completed) refresh when the database saves, and autosave is slow
            try? modelContext.save()
            // hide the markers of the new attempt until it has landed
            hidesMostRecentMarkers = game.attempts.count > attemptCount
        } completion: {
            withAnimation(.guess) {
                hidesMostRecentMarkers = false
            }
        }
    }
    
    func restart() {
        withAnimation(.restart) {
            // the guess only has to fade in when the game was won (it was gone)
            restarting = game.isOver
            game.restart()
            selection = 0
        } completion: {
            withAnimation(.restart) {
                restarting = false
            }
        }
    }
}

extension View {
    func trackElapsedTime(in game: CodeBreaker) -> some View {
        modifier(ElapsedTimeTracker(game: game))
    }
}

// the timer runs only while the game is on screen and the app is active
struct ElapsedTimeTracker: ViewModifier {
    // MARK: Data In
    @Environment(\.modelContext) var modelContext
    @Environment(\.scenePhase) var scenePhase
    
    // MARK: Data Shared with Me
    let game: CodeBreaker
    
    // publishes every time the database is about to save
    var modelContextWillSavePublisher: NotificationCenter.Publisher {
        NotificationCenter.default.publisher(for: ModelContext.willSave, object: modelContext)
    }
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                game.startTimer()
            }
            .onDisappear {
                game.pauseTimer()
            }
            // on iPad the same View stays, only the game changes
            .onChange(of: game) { oldGame, newGame in
                oldGame.pauseTimer()
                newGame.startTimer()
            }
            .onChange(of: scenePhase) {
                switch scenePhase {
                case .active: game.startTimer()
                case .background: game.pauseTimer()
                default: break  // .inactive is only a transition
                }
            }
            .onReceive(modelContextWillSavePublisher) { _ in
                game.updateElapsedTime()
            }
    }
}

fileprivate struct Constants {
    static let pegChooserMaxHeight: CGFloat = 90
}

#Preview(traits: .swiftData) {
    @Previewable @State var game = CodeBreaker(name: "Preview", pegChoices: ["red", "blue", "orange"])
    NavigationStack {
        CodeBreakerView(game: game)
    }
}
