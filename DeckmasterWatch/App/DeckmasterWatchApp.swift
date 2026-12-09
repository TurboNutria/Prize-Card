import SwiftUI

@main
struct DeckmasterWatchApp: App {
    @State private var session = WatchSession()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(session)
                .fontDesign(.rounded)
        }
    }
}
