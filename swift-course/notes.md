# Lesson 01

- A View is a bag of LEGO.
- VStack has parameters: alignment, spacing and content (a function).
- @ViewBuilder is a bag of LEGO too.
- Never write `TupleView<()>`. Write `some View` and let the compiler do its work.

We use closures instead of this:

```swift
@ViewBuilder
func greeting() -> some View {
    Image(systemName: "globe")
    Text("greetings!")
    Text("Howdy!")
    Circle()
}
```

The correct way to use it:

```swift
struct ContentView: View {
    var body: some View {
        VStack(alignment: .center, spacing: 1, content: {
            Image(systemName: "globe")
            Text("greetings!")
            Text("Howdy!")
            Circle()
        })
    }
}
```

We also don't add @ViewBuilder to content, because content already has it.

The best-looking View is the one where we don't write content
and skip the VStack parameters we don't need:

```swift
struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
            Text("greetings!")
            Text("Howdy!")
            Circle()
        }
    }
}
```


# Lesson 02

## Modifiers

- `.font` is a function for Text, it returns a modified Text.
- There are also `.foregroundStyle`, `.padding`, `.background`, etc.
- That's how we make chains of functions. The order matters: `.background` after `.padding` colors the padded area too.

```swift
struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
            Text("Welcome to CS193p!")
                .padding()
                .foregroundStyle(.green)
                .background(.yellow)
            Text("Greetings!")
            Circle()
        }
    }
}
```

We can also put modifiers on the whole view. They apply to everything inside, but a modifier on a single view wins (the green text stays green):

```swift
struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
            Text("Welcome to CS193p!")
                .padding()
                .foregroundStyle(.green)
                .background(.yellow)
            Text("Greetings!")
            Circle()
        }
        .font(.largeTitle)
        .padding()
        .foregroundStyle(.blue)
    }
}
```

## Functions that return a View, ForEach

- A function can have parameters, and we can give them default values.
- `colors.indices` gives a collection of indexes (0, 1, 2...) instead of the array itself.
- `ForEach` is like a loop (like `for`), it makes a View for every element.
- `id: \.self` tells ForEach that every index is unique.

```swift
func pegs(colors: Array<Color> = []) -> some View {
    HStack {
        ForEach(colors.indices, id: \.self) { index in
            Circle().foregroundStyle(colors[index])
        }
    }
}
```

## Shapes

- `RoundedRectangle` has a required parameter `cornerRadius`.
- We can use modifiers like `.aspectRatio` etc.
- `.fill` fills a Circle with a color, `.strokeBorder` draws only the border.
- For black or white it's better to use `Color.primary`, because it depends on the UI theme (light or dark).
- `.opacity` is for transparency.

```swift
func pegs(colors: Array<Color> = []) -> some View {
    HStack {
        ForEach(colors.indices, id: \.self) { index in
            RoundedRectangle(cornerRadius: 10)
                .aspectRatio(1, contentMode: .fit)
                .foregroundStyle(colors[index])
        }
        HStack {
            VStack {
                Circle()
                Circle().strokeBorder(Color.primary, lineWidth: 3).aspectRatio(1, contentMode: .fit)
            }
            VStack {
                Circle()
                Circle().opacity(0)
            }
        }
    }
}
```

## enum and our own View

An enum is like a struct, except it has no stored vars, instead it has cases:

```swift
enum Match {
    case nomatch
    case exact
    case inexact
}
```

And we can make our own View struct:

```swift
struct MatchMarkers: View {
    var matches: [Match]

    var body: some View {
        HStack {
            VStack {
                matchMarker(peg: 0)
                matchMarker(peg: 1)
            }
            VStack {
                matchMarker(peg: 2)
                matchMarker(peg: 3)
            }
        }
    }

    func matchMarker(peg: Int) -> some View {
        let exactCount: Int = matches.count(where: { match in match == .exact })
        let foundCount: Int = matches.count(where: { match in match != .nomatch })
        return Circle()
            .strokeBorder(foundCount > peg ? Color.primary : Color.clear, lineWidth: 2)
            .background(Circle().foregroundStyle(exactCount > peg ? Color.primary : Color.clear))
            .aspectRatio(1, contentMode: .fit)
    }
}
```

# Lesson 03

## matchMarker and return

- 3 ways to write matchMarker:
  - write return Circle (the normal way)
  - put @ViewBuilder before func, then return is not needed
  - if the function is one line, return is not needed at all
- some people don't like @ViewBuilder on func and prefer "helicopter View" MatchMarker with peg as argument

## ternary operator

- ? : is like a small if-else, `exactCount > peg ? Color.primary : Color.clear`
- we use it a lot in SwiftUI as arguments for modifiers

## closures and $0

how we get to the short version of count(where:):
1. no need for ": Int", type inference does it
2. first make a normal func isExact and pass it by name
3. remove return and Match. (just .exact)
4. put the code inside { } instead of the name, arguments go inside and we separate them from code with "in"
5. remove types and parentheses, Swift knows them
6. use $0 for the first argument, so no need for "match in"
7. trailing closure: remove "where:" and put closure outside the parentheses

```swift
let exactCount = matches.count { $0 == .exact }
let foundCount = matches.count { $0 != .nomatch }
```

"index in" in ForEach is the same thing. passing functions to functions is functional programming, we will do it a lot.

## Model and UI

- Model is the data and logic of the app (for us it's the CodeBreaker game), it doesn't depend on UI
- UI is just a shell that shows Model
- SwiftUI is declarative (we declare how things look) and reactive (UI changes by itself when Model changes)
- we don't want 2 sources of truth, structs help because they are copied and read-only
- @State means "this var is the source of truth"

## struct vs class

- struct and enum are value types (copied), class is reference type (pointer to the heap)
- let struct can't be changed, let class can still be changed inside
- passing struct to function gives a copy, so it can't be broken. Swift copies only when we change something, so it's not slow
- class is good for sharing and has identity (the pointer). struct has no identity, so for ForEach we add var id (Identifiable)
- Views are structs and read-only. UI changes because SwiftUI calls var body again

## struct things

- function parameter can have 2 names, outside one and inside one. `_` means no name for the caller: `multiply(5, by: 6)`
- init sets all vars, no static and no return. if there is no init we get the default one

## enum

- every case can have its own data (associated data)
- switch must have every case, we can use break (do nothing) and default (all others), no fallthrough
- to get associated data: `case .drink(let brand, _):`, _ means "I don't care"
- CaseIterable gives .allCases

## generics

- `struct Array<Element>`, Element is a placeholder, it becomes a real type when we write `Array<Int>`
- VStack is also generic, Content can be any View

## Optional

- for variables that can have no value (Swift doesn't use null or -1)
- Optional is an enum with 2 cases, .none and .some(T)
- sugar:
  - `String?` is Optional<String>, nil is .none
  - `hello!` forces the value, crashes if nil
  - `if let safeHello = hello { }` is the normal way to get value
  - `??` gives default value if nil: `x ?? "foo"`
- failable init is `init?`, it can return nil

# Lesson 04

## Model

- CodeBreaker has: masterCode, guess, attempts, pegChoices. Code has: kind and pegs
- `typealias Peg = Color`, Peg is just another name for Color
- Model should import only Foundation. Color is a UI thing, so for now we import SwiftUI, but in Assignment 2 Peg will be String
- enum Kind is inside Code, so its full name is Code.Kind (namespacing)
- every var needs a value, so we use defaults or init. A let can get its value in init
- rename with right-click → Refactor → Rename (not search and replace)
- the Model does the logic, the UI only shows it and sends taps: `.onTapGesture { game.changeGuessPeg(at: index) }`

## Optionals in changeGuessPeg

- `firstIndex(of:)` returns Optional, so we use `if let`
- `pegChoices.first` is also Optional, `?? Code.missing` gives default (`!` is only for development)
- `static let missing: Peg = .clear`, we write `Code.missing` because Swift can't infer it for a Peg

## mutating and @State

- struct is immutable, so a function that changes it must be `mutating`
- never use mutating in Views, var body is read-only
- `@State` makes a State struct with a pointer to the heap (hidden `_game`), the only way to have a mutable var in a View
- UI updates by itself when the Model changes, only the changed part

## value types

- `var attempt = guess` makes a copy, so changing attempt doesn't change guess
- no garbage collection in Swift, only automatic reference counting for classes
- ForEach over attempts uses `.indices` because attempts can repeat

## associated data and Equatable

- only attempt needs matches, so `case attempt([Match])`
- `var matches` uses switch to get them: `case .attempt(let matches)`
- == is a static func. Enums without associated data get it for free. With associated data we write `: Equatable` and Swift makes it if all data is Equatable
- a complex ViewBuilder can compile very slow

## UI things

- `.overlay` puts a View on top and makes it fit the size (not like ZStack). Used for guessButton inside MatchMarkers
- `.font(.system(size: 80))` and `.minimumScaleFactor(0.1)` make text fit the space
- `.clear` peg doesn't get taps, so `.contentShape(Rectangle())`
- `withAnimation` animates the change

# Lesson 05

## Layout

- container offers space → each view chooses its own size → container places it
- HStack/VStack offer space to the least flexible view first, then take away the used space and offer the rest
- not flexible: Text, Image. almost flexible: Circle. fully flexible: Rectangle (offered last)
- container with a fully flexible view inside is also flexible
- `.layoutPriority()` changes who is offered first (default 0)
- Lazy stacks only lay out what is on screen (for ScrollView). LazyVGrid, Grid, ViewThatFits, Form and List are other containers
- `.overlay` and `.background` take their size from the main view. For debugging: `.background(Rectangle().foregroundColor(.red))`
- padding and aspectRatio affect layout, font doesn't

## MatchMarkers fix

- layout should stay the same when `matches` is empty
- `matches` for master and guess makes no sense, so it is an Optional (`[Match]?`, nil for non-attempts)
- guess button goes into an `.overlay` on a clear square Rectangle, so it is the same size as a peg

## match(against:)

- closures capture local variables around them
- `reversed()` returns ReversedCollection, so wrap it with `Array()`
- in `if` a comma means "and"

## Data flow

- data in: `let`, var with default value, init, environment
- owned data: `@State`. shared data: `@Binding`
- put all data flow at the top of the View with `// MARK:` comments
- `@Environment(\.colorScheme)` reads environment values, `.environment(...)` changes them for a view and its subviews
- @State is for UI things (the Model should be given to the View later), and always private
- @Binding is never private, `$myData` is a Binding to @State
- `@escaping` for a function that is stored and called later (like Button action)
- @Observable (later) is like @Binding for classes


# Lesson 06
## Refactoring

- Refactor → Extract Selection to File moves a struct into its own file (did it for `Code`)
- big chunks of a View go into separate "helicopter Views": `PegView`, `CodeView`, `PegChooser`
- create new files with File → New → File from Template and check the folder

## // MARK

- `// MARK: Data In`, `Data Owned by Me`, `Data Shared with Me`, `Data Out Function`, `// MARK: - Body`
- the dash draws a divider line in the jump bar
- needed in A3 to get used to where data comes from and goes to

## Data flow

- `@State private` = my data, I am the source of truth
- `@Binding` = someone else's data that I can change. Not private, no default value, always var. Pass it with `$selection`
- two `@State`s for the same thing = two sources of truth and weird bugs (selection jumped to the wrong place)
- if a View only reads the data, use `let`, not `@Binding`
- Binding is not a pointer, it has get/set inside that reach the other @State

## Designing data in

- don't pass the whole `game` as @Binding just because it is easier to paste code
- think what the View does: `PegChooser` shows `choices` and lets you choose → `let choices` and `onChoose: (Peg) -> Void`
- what happens on choose (`setGuessPeg`, moving selection) is decided by the caller
- `onChoose?(peg)`: if the function is Optional, it does nothing when nil

## Small stuff

- `ForEach(pegChoices, id: \.self)` without `.indices` because items are unique (should be a `Set`)
- `Button(action:label:)`: two closures at the end, second one needs `label:`. Any View can be a label
- `guard` is an `if` at the start of a function that protects it from bad input
- `.background` puts a View behind, `.overlay` on top
- `.opacity` looks bad in dark mode, so `extension Color` with own light gray
- `CGFloat` is Double for drawing, they are mostly interchangeable now
- Optional chaining: `attempts.last?.pegs == masterCode.pegs`, whole thing is nil if something is nil
- computed vars (`isOver`, `pegCount`) are better than storing and syncing

## Magic numbers

- constants go to a struct inside the View with only `static let`s: `Selection.border`, `GuessButton.maximumFontSize`
- all in one place and names work as documentation
- can be moved to another file with `extension CodeBreakerView`

## Bugs

- `randomize` looped over `pegChoices.indices`, should be `pegs.indices` (crash when pegChoices > pegs)
- AI autocomplete can pick a similar name, check it
- preview crashed → run in simulator
- `EXC_BAD_ACCESS` with fine code → Product → Clean Build Folder

## Model

- `guess.reset()` after an attempt, View updates itself because it reflects the Model
- `master(isHidden: Bool)`: associated data only for master, so `isHidden` is computed and false for the rest
- `isOver` reveals the master, `selection = 0` after a guess
- hide master with `.overlay` and `if code.isHidden`, show `guess` only while the game is not over


# Lesson 07

## Generic View with a ViewBuilder

- `CodeView` takes an `ancillaryView` for the square at the end (Guess button, MatchMarkers or nothing), same idea as the content of VStack
- `some View` doesn't work as a stored property type, so CodeView is generic: `CodeView<AncillaryView>: View where AncillaryView: View`
- it has to be a function (`@ViewBuilder let ancillaryView: () -> AncillaryView`), a ViewBuilder needs a function
- custom `init` gives defaults: `selection = .constant(-1)`, `ancillaryView = { EmptyView() }`
- in init `_selection = selection` (the Binding itself), `selection` is only a computed property made by @Binding
- no static stored properties in generic types, so `Selection` is `fileprivate` outside of CodeView

## Animation

- only changes can be animated: arguments of View modifiers and Views coming and going (transitions)
- in the code everything changes instantly, the user just sees it a bit later
- a View has to be on screen already, a transition needs its container on screen too
- implicit: `.animation(_, value:)` only animates what is inside the View above it, and only when `value` changes. Order matters. `nil` turns it off
- explicit: `withAnimation` animates everything that changes in the block. `.animation()` and `.transaction()` fine tune it
- `.transition(...)` says how a View comes and goes. Default is opacity. `.asymmetric(insertion:removal:)` for different ones
- `.matchedGeometryEffect(id:in:)` with `@Namespace` flies a View from one place to another (selection box)
- `.onAppear` runs when the View appears, `.onChange(of:)` when the value changes


# Lesson 08

Animations were slowed down to 3 seconds to tune them, then back to default.

## Constants for animation

- constants live in extensions: `extension Animation { static let guess = ... }`, `extension AnyTransition { static let pegChooser = ... }`
- type inference makes it `withAnimation(.guess)`, `.transition(.pegChooser)`
- if it needs data, it is a `static func`: `.transition(.attempt(game.isOver))`
- my own View modifier goes into an extension of View (`flexibleSystemFont()`), all extensions in `UIExtensions`

## Chaining animations

- `withAnimation(_, _ body:, completion:)`, `completion` runs when the animation is done
- restart is 2 steps: first `restarting = true` (the guess comes back), then in the completion the real restart, so the attempts don't slide under the guess
- same for the markers: `hidesMostRecentMarkers` hides the markers of the new attempt until it has landed
- little @State like this for UI is normal

## Turning animation off

- `.animation(nil, value:)` is when something changes
- `.transaction { $0.animation = nil }` is for some state. Used on the hidden master code, so it never fades
- the transaction is made by withAnimation, it applies to everything changed in the block
- modifiers that should still animate go AFTER `.animation(nil, ...)`

## Transitions

- `.move(edge: .bottom)` doesn't leave the screen because of the safe area, so `.offset(x: 0, y: 200)` (magic number for now)
- new Views can only fade in if nothing is sliding out under them

## Selection

- `.animation(_, value:)` does nothing for a View that is just coming on screen (it is in an `if`)
- fix: put the `if` into a `Group` (container that does nothing) and animate the Group
- `matchedGeometryEffect` on the selection box makes it slide between pegs


# Lesson 09

## Pop quiz: guess row blinks on restart

- debug animations: slow them down first, then look at which Views are involved
- the culprit was `.opacity(restarting ? 0 : 1)`. It is needed only when the game is over
- fix: `restarting = game.isOver` in `restart()`, then no `|| restarting` and no slide down needed

## `.frame(width:height:)`

- don't use it, the app has to work on iPad (A4). Use aspect ratios, `maxWidth`/`maxHeight` are ok

## Elapsed time

- Model owns `startTime` and `endTime: Date?` (set when the game is over)
- `Text(date, format: .offset(to: startTime, allowedFields: [.minute, .second]))`
- `Date.now` in body is evaluated once, so no ticking. `TimeDataSource<Date>.currentDate` ticks by itself
- `.monospaced()` and `.lineLimit(1)` so it doesn't jump or wrap

## Protocols

- they are mostly code sharing: `extension View` gives all the modifiers
- `some` hides the type, known at compile time. `any` is a slow runtime box, avoid it (ask the teacher first)

## Equatable, Hashable, Identifiable

- Equatable: `==` is just a func, usually synthesized. SwiftUI uses it to see if something changed, so don't make `Code ==` compare only pegs (hidden master would not update)
- Hashable: equal things must have equal hashes, usually synthesized
- Identifiable (`var id`): must be unique, stable and Hashable. Indices as id only work when items are added or removed at the end
- first try to calculate the id from the vars, UUID is the last resort

## Class

- reference type, passed as a pointer. Needs `@Observable` so the UI sees the changes
- next: `CodeBreaker` becomes an `@Observable` class


# Lesson 10

## ForEach without indices

- `ForEach(game.attempts, id: \.pegs)` instead of indices. Pegs are unique (duplicate guesses are ignored), stable (an attempt never changes) and Hashable
- because ids are stable now, the most recent attempt can go first: `attempts.insert(attempt, at: 0)`, `isOver` checks `attempts.first`
- making `Code` Hashable also works, but is pointless when `\.pegs` does the job
- `Code: Identifiable` (`var id { pegs }`) would work too, but I wouldn't: the identity of a Code is not only its pegs (master, guess and attempt can have the same pegs)

## List and navigation

- `List` = ScrollView + VStack + dividers + ForEach. `.listStyle(.plain)` for choosing, `.grouped` for settings
- the row is its own helicopter View (`GameSummary`), previews can be put in a `List` to see the real look
- `NavigationStack` is the root. It makes `NavigationLink` work and shows the back button and the toolbar
- `NavigationLink(value:)` + `.navigationDestination(for: Type.self)` builds the destination only on tap. The value must be Hashable. Different value types can have different destinations (the Cheat link)
- `.toolbar` goes on the View that is shown in the stack, not on the stack. Use semantic placements (`.primaryAction`, `.automatic`) and let SwiftUI choose the side
- `EditButton` in the toolbar gives edit mode (delete and move)
- `"^[\(count) attempt](inflect: true)"` does the plural itself (works in other languages too)
- `@Previewable @State` for state in a `#Preview` (not private)

## Class as Model

- `CodeBreaker` is now `@Observable class`. No more `mutating`, no `@Binding`: the View gets `let game: CodeBreaker` (pointer)
- without `@Observable` the model changes but the UI doesn't see it (selection still worked, it is `@State`)
- a class is Identifiable for free. Hashable and Equatable go in an extension and use only the `id`
- `.onDelete` and `.onMove` on ForEach (`games.remove(atOffsets:)`, `games.move(fromOffsets:toOffset:)`) because `List($games, editActions:)` needs a Binding
- `restart()` is a method of the same game now, so the game keeps its length and pegs


# Lesson 11

## iPad and Mac

- `NavigationStack` is a stack of cards. `NavigationSplitView` splits the screen, on iPhone (compact width) it behaves like a stack, so no "if iPad" is needed
- `NavigationSplitView(columnVisibility: .constant(.all))` + `.navigationSplitViewStyle(.balanced)` keeps both panes on screen. `.constant` because I don't care what the user does with the Binding
- Mac: Destinations, remove macOS, add Mac (Designed for iPad). Mac has no swipe, but drag to move works without edit mode
- no `.frame(width:height:)`. `.frame(maxHeight:)` is ok (the keyboard on a 3 peg game was huge), put the number into a constants struct

## Titles and selection

- `.navigationTitle` and `.navigationBarTitleDisplayMode(.inline)` go on the View that is shown
- `List(selection: $selection)`: the type is the type of the `NavigationLink` values (`CodeBreaker?`). Clicking a link sets it, setting it clicks the link
- if I own the selection, the detail is mine: `if let selection { CodeBreakerView(...) } else { Text("Choose a game!") }` and `.navigationDestination` is not used anymore
- `.contextMenu` = right click (Mac) or long press (iOS). Buttons with a systemImage, `role: .destructive` is shown red
- `withAnimation` for every new change (delete, add)
- after a delete `onChange(of: games)` clears the selection if the game is gone. Works for swipe too
- `onAppear` can run many times (iPhone, coming back), so `addSampleGames()` only adds if `games.isEmpty`
- big Views become helicopter Views (`GameList`). Binding comes first, owned data after

## Editor

- `Form` = List with formatting, scrolls above the keyboard. `TextField("Name", text: $game.name)`
- to bind into an `@Observable` you need `@Bindable var game`. It can bind to `$game.pegChoices[index]` too, so the var can't be `let`
- `ColorPicker` for Color pegs. In my project pegs are Strings, so TextFields
- in a `#Preview` an `@Observable` needs `@Previewable` too
- next lecture: how to show the editor (sheet)


# Lesson 12

## Sheet, editor

- a sheet is a modal View: `.sheet(isPresented:) { ... }` near the button. Always cancellable, animated by itself (no `withAnimation`)
- `GameEditor` has Cancel (`.cancellationAction`) and Done (`.confirmationAction`) in the toolbar. It needs a `NavigationStack`, otherwise no toolbar
- `@Environment(\.dismiss)` is a function that closes the sheet. Done calls `onChoose()` (closure from outside) and then `dismiss()`
- `TextField` modifiers: `.onSubmit` (return key), `.autocapitalization(.words)`, `.autocorrectionDisabled()`
- `.disabled(...)` works, but an `.alert("Title", isPresented:) { buttons } message: { Text }` explains why, so Done stays enabled
- UI can add to the Model in an `extension CodeBreaker { var isValid }` (counts as UI code). `Set` has no duplicates
- my own `button(_:systemImage:color:action:)` with `.tint(color)`, `color` is Optional with `nil` default. `@escaping` because it's stored
- `_` as the external name so the call is `button("Add Peg", ...)`
- when two pieces of state mean the same, make one a computed `Binding(get:set:)`: `showGameEditor` is `gameToEdit != nil`, and false sets `gameToEdit = nil`. No `onChange` and no `onDismiss` needed

## Editing games

- the same editor is used for Add and Edit: `gameToEdit` is the new game or the existing one
- the editor works on a copy (a class doesn't copy itself), Done swaps it in (`games[index] = copy`) or inserts at 0
- context menu `Edit` and `.swipeActions(edge: .leading)` with `.tint(.accentColor)` (no swipe on the Mac)
- a comment when two names look alike: `editButton(for:)` vs `EditButton()`

## Elapsed time (again)

- the timer must run only while the game is on screen: `startTime: Date?` (nil = paused), `elapsedTime` collects the past
- `pauseTimer()` adds `Date.now.timeIntervalSince(startTime)`, `startTimer()` sets `startTime = .now`. The format starts at `startTime - elapsedTime`. Pause icon when paused
- `onAppear`/`onDisappear` is enough on iPhone. On iPad the same View just gets another game, so `.onChange(of: game) { old, new in ... }`
- `@Environment(\.scenePhase)`: `.active` start, `.background` pause, `.inactive` is only a transition
- a real `ViewModifier` (`ElapsedTimeTracker`) can have its own `@Environment`, `View.trackElapsedTime(in:)` is the nice name for it

# Lesson 13

## SwiftData basics

- persistence: data survives quit/kill/reboot. SwiftData stores it in SQL, but I only work with normal Swift classes
- `@Model` replaces `@Observable` (it is already observable) and works only on classes. So a struct in the Model becomes a class: no `mutating`, and `var a = b` is a pointer, not a copy
- `@Model` also gives Identifiable, Hashable, Equatable for free, so my extension is deleted
- allowed vars: numbers, String, Bool, Date, Data, another `@Model` (a relationship, own table), Codable (a blob, can't search inside), Optionals, Arrays of these
- Arrays of `@Model` come back unordered, I have to order `attempts` myself
- a type that doesn't fit: store a primitive `_kind: String` and a computed `kind` with get/set. The rest of the code doesn't notice

## Attributes, context, container

- `@Relationship(deleteRule: .cascade)`: deleting a game deletes its Codes. `@Transient`: never stored (`startTime`). Careful, a `@Transient` change may not refresh the UI
- `@Environment(\.modelContext)` is the handle: `insert()`, `delete()`, `fetch()`, `save()`
- `.modelContainer(for: CodeBreaker.self)` on the top View in `@main`. Reaching `Code` through the relationship is enough
- `@Query` is a fetch that always keeps an Array up to date. `#Predicate` becomes SQL: simple math/comparison, dot notation, no computed vars, only `let` captured, Strings are case-sensitive
- `throws` needs `try` and `do { } catch { }`. `try!` crashes, `try?` gives nil

## What I did

- `Code` is a `@Model` class. `init` sets `pegs` first, because `kind` is computed and everything stored must be ready before it
- `Kind` to/from String (from ChatGPT): `description` and a non-failable `init(_:)`. String instead of Codable so it can be searched later. `Match: String` gives `rawValue` for free, `Kind: String` is impossible (associated data)
- bug from class instead of struct: `var attempt = guess` was one shared object, so I make a real `Code(kind:pegs:)`
- my `Peg` is already a String, so no hex Color conversion
- `.modelContainer(for:)` in the App. Nothing is inserted yet, so nothing is saved

# Lesson 14

## Previews with a database

- `#Preview` isn't a View, so no `.modelContainer()` on it. A preview trait does it: `#Preview(traits: .swiftData)`
- a `PreviewModifier` with `makeSharedContext()` (async throws, in-memory `ModelContainer`) and `body(content:context:)`. Plus a static `swiftData` in `extension PreviewTrait where T == Preview.ViewTraits`, `@MainActor`
- Views that don't take a game don't need it

## The database is the source of truth

- `@State var games` becomes `@Query var games`. Read-only, always matches the database. Write only with `modelContext.insert()` / `delete()`
- they don't change `games` right away, only on the next UI pass. So selecting a fresh game right after `insert` crashes
- `.onMove` is gone, the order comes from the sort. Editing = delete the old game + insert the copy
- autosave runs when the app goes to the background, Stop in Xcode loses the last changes. A new var changes the schema and old data can't load: delete the app from the simulator
- `fetchCount` only counts in SQL, cheaper than `fetch`. `try?` gives an Optional

## Attempts order

- after relaunch the attempts came back random (`[Code]` is another table)
- fix: `timestamp = Date.now` in `Code`, stored `_attempts`, and computed `attempts` that sorts by timestamp
- `@Transient startTime` fix: touch `elapsedTime += 0.00001` when setting it

## Sort and search

- `@Query` changes only in the View's `init`: `_games = Query(filter:sort:order:)`. So `GameList` gets `sortBy` and `nameContains`, while `Picker` and `.searchable` stay in `GameChooser`
- `Query(sort: \CodeBreaker.name)` needs the type, `SortDescriptor` doesn't
- `Picker` + `CaseIterable` enum + `ForEach(allCases, id: \.self)`, `.pickerStyle(.segmented)`, a `title` var for nice text, `$sortOption.animation(.default)`
- `lastAttemptDate` with `order: .reverse`, starts as `.now` (nil gives random order)
- predicate has no `lowercased()`, so make constants outside and check `contains(lowercase) || contains(capitalized)`

# Lesson 15

## Small demo changes

- searching animates too: `.animation(.easeOut, value: search)` on the list
- new sort option `completed`: a new `case` and the compiler shows every `switch` to fix. The predicate adds `!completedOnly || game.isOver`
- the predicate crashed because `isOver` was computed, and SQL can't see computed vars. So `isOver` is stored and set in `attemptGuess` and `restart`. In a predicate use the stored `_attempts`, not the computed `attempts` (the console says it)
- `elapsedTime` was old in the database. `ElapsedTimeTracker` listens with `.onReceive(NotificationCenter.default.publisher(for: ModelContext.willSave, object: modelContext))` and calls `game.updateElapsedTime()`

## Multithreading (concepts)

- the UI must never freeze, so slow work (network, heavy CPU) goes to another thread. Swift makes the threads, I only mark what is safe
- problem: data races (two threads change one Array)
- **actor**: like a class (reference type, no inheritance), but only one func/var runs at a time, and a func runs to the end or to a suspension point. My `@Observable` Model is not on an actor, so it's not thread safe
- the whole UI runs on `@MainActor`. `@MainActor` on a var, func or class puts it there too. It's the cheap protection for a Model that loads from the network (`Words`)
- `async` marks a func that may suspend, the call needs `await` (like `throws` and `try`). Other code in the actor runs meanwhile, so after an `await` the world may have changed
- `await` works only in an async context: an `async` func or a `Task { }` (returns at once, runs the closure later, can be cancelled). `.task { }` lives while the View is on screen, `.refreshable { }` is pull to refresh
- `Sendable`: what can cross actor boundaries. Structs of value types yes, actors always, classes mostly no
- Build Settings -> Strict Concurrency Checking: Complete shows unsafe places
- in `Words`: `@MainActor` on the class and the slow loading in a private `async` func. `@Entry` can't have a main actor default, so a `WordsKey`

# Lesson 16

## Shapes and GeometryReader

- custom `Shape` = a struct with `path(in rect: CGRect) -> Path`: `move(to:)`, `addLine(to:)`, `closeSubpath()`. My `Diamond` connects the middle points of the 4 sides. `.contentShape(shape)` makes it the tap area
- `GeometryReader` gives a `GeometryProxy` (`size`, `frame(in: .global)`). It takes all the space, so `.aspectRatio` and `.frame(maxHeight:)` shrink it
- the peg chooser slid off with a magic `offset(y: 200)`. Now a `GeometryReader` around the app puts the scene frame in the environment (`@Entry var sceneFrame`), and the chooser slides `sceneFrame.maxY - geometry.frame(in: .global).minY`. The `if` must be inside the `GeometryReader`, so the reader stays and only the chooser has the transition

## Gestures

- `RotateGesture` (`value.rotation`), `MagnifyGesture` (`value.magnification`). `.highPriorityGesture` wins over the gestures of Views inside (and the system ones in iOS 26)
- pinch = two states: `@State` size after the last pinch + `@State` pinch in progress (set in `onChanged`, reset in `onEnded`). The shown size combines both
- `*` for the `Size` enum is just a static func. `AnyLayout(HStackLayout())` or `VStackLayout` lets the same Views switch layouts and animate it

## Persistence

- `Codable` needs `CodingKeys`, `encode(to:)` and `convenience init(from:)` by hand for `@Model`. The class must be `final` with an `init()`, and `Code` gets a `game` back pointer (`inverse:`). What isn't in `CodingKeys` isn't saved (`startTime`)
- `JSONEncoder().encode(game)`, `JSONDecoder().decode(CodeBreaker.self, from: data)`
- `URL.documentsDirectory` = the app's Documents folder. Files in the app are in `Bundle.main.paths(forResourcesOfType:inDirectory:)`. Sample games are JSON files loaded with `await URLSession.shared.data(from:)` (file or web URL, same code) in `.task`
- other storage: `UserDefaults` (small settings), `FileManager`, SwiftData
