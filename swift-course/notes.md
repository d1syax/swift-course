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
