//
//  ContentView.swift
//  swift-course
//
//  Created by mac on 11.11.2026.
//

import SwiftUI

// NOTES (Lecture 1)
//
// A View is a bag of LEGO.
// VStack has parameters: alignment, spacing and content (a function).
// @ViewBuilder is a bag of LEGO too.
// Never write TupleView<()>. Write some View and let the compiler do its work.

// We use closures instead of this:

/*  @ViewBuilder
 func greeting() -> some View {
     Image(systemName: "globe")
     Text("greetings!")
     Text("Howdy!")
     Circle()
 }
 */

// The correct way to use it:

/* struct ContentView: View {
 var body: some View {
     VStack(alignment: .center, spacing: 1, content: {
         Image(systemName: "globe")
         Text("greetings!")
         Text("Howdy!")
         Circle()
     })
  }
}
*/

// We also don't add @ViewBuilder to content, because content already has it.

// The best-looking View is the one where we don't write content
// and skip the VStack parameters we don't need:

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

#Preview {
    ContentView()
}
