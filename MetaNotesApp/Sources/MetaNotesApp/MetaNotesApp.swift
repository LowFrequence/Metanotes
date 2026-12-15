import SwiftUI

@main
struct MetaNotesApp: App {
    var body: some Scene {
        Window("MetaNotes", id: "main") {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}
