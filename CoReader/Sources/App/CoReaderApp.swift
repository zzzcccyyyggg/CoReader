import SwiftUI

@main
struct CoReaderApp: App {
    @StateObject private var appEnvironment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appEnvironment)
                .environmentObject(appEnvironment.settingsStore)
        }
    }
}
