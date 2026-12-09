# Code Breaker (swift-course)

A SwiftUI / SwiftData implementation of the **Code Breaker** (Mastermind) game for iPhone and iPad, built while following Stanford's CS193p course. The repository also contains **CodeWord**, a word-guessing variant built from the course assignments.

## What it does

- The app picks a secret code of colored pegs (or emoji). You guess it in as few tries as you can.
- After each guess it shows a marker per peg: filled circle = right peg, right place; ring = right peg, wrong place.
- Several games at once, saved on the device. Search by name, sort by name, recent or completed, resize the cards with a pinch.
- Create and edit your own games (name and set of pegs: color names or emoji).
- Timer per game, a keyboard that slides away after you win, a rotate gesture to pick pegs, JSON export of a game.

## Project layout

```
swift-course/
  CodeBreakerApp.swift   app entry point, database, screen frame
  Model/
    Code.swift           one row of pegs, match logic, Codable
    CodeBreaker.swift    the game: secret, guess, attempts, timer, Codable
  UI/
    GameChooser.swift    split view: game list + game screen
    GameList.swift       list from SwiftData, search, sort, edit, sample games
    GameSummary.swift    one game card in the list (3 sizes)
    GameEditor.swift     sheet to create / edit a game
    PegChoicesChooser.swift  editable list of pegs
    CodeBreakerView.swift    the game screen, gestures, timer tracking
    CodeView.swift       one row of pegs with selection
    PegView.swift        one peg (diamond, color or emoji)
    PegChooser.swift     peg keyboard
    MatchMarkers.swift   hint circles
    ElapsedTime.swift    timer label
    UIExtensions.swift   animations, Color(name:), Diamond shape, preview helper
  Sample Games/          starter games as JSON
  notes.md               short notes for lessons 1-16
CodeWord/                word-guessing variant (assignments 3-5)
```

## How it works

```
CodeBreakerApp -> GameChooser -> GameList (@Query from SwiftData)
                                   |
                                   v  select a game
                           CodeBreakerView(game)
                                   |
        tap a peg in PegChooser -> game.setGuessPeg
        press Guess             -> game.attemptGuess
                                   |
                                   v
                 Code.match(against:) compares with the secret
                                   |
                                   v
         attempt saved by SwiftData -> UI redraws (rows + markers)
         full match: isOver = true, secret revealed, timer stops
```

The model knows nothing about the UI: views only read the model and call its methods.

## CodeWord

Same structure, but pegs are letters and the secret is a word. Guesses are checked with `UITextChecker`, words are loaded from the course site (with offline placeholders), colors and peg shape are configurable in Settings.

## Changes compared with the lecture code

- `Peg = String`: a peg is a color name or an emoji, so one game can use colors and another emoji.
- `Color(name:)` turns a color name into a color.
- `pegCount` parameter, so the code length is not fixed.
- Game editor with text fields for pegs.
- Own JSON format, and the database is saved after each guess.

## Run it

Open `swift-course.xcodeproj` (or `CodeWord/CodeWord.xcodeproj`) in Xcode and run on an iPhone or iPad simulator. SwiftUI with SwiftData, so it needs a recent Xcode and iOS. CodeWord needs internet for the full word list; without it, it uses a few placeholder words.

## Course and credits

- Course: [Stanford CS193p, Developing Applications for iOS using SwiftUI](https://cs193p.stanford.edu), Spring 2025 lectures and assignments.
- Lecture code by the course instructor, adapted by [d1syax](https://github.com/d1syax).
