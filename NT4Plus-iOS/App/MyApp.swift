import SwiftUI

@main struct MyApp: App {
    init() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-NT42Smoke") {
            do { print(try CoreDataSmokeTest.run()) }
            catch { assertionFailure("NT42 smoke test failed: \(error)") }
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
