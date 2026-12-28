import SwiftUI

@main
struct mcSwiftUIApp: App {
    @StateObject private var store = GameMatchStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
