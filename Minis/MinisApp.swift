import SwiftUI

@main
@MainActor
struct MinisApp: App {
    @StateObject private var store = ChatStore()

    var body: some Scene {
        WindowGroup {
            ChatView(store: store)
        }
    }
}
