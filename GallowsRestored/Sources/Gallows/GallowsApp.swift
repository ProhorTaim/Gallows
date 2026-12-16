import SwiftUI

@main
struct GallowsApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var progress = ProgressStore.shared
    @AppStorage("Gallows.appearance") private var appearance = AppAppearanceMode.system.rawValue

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(progress)
                .preferredColorScheme(AppAppearanceMode(rawValue: appearance)?.colorScheme)
        }
    }
}
