import UIKit
import OSLog
import FirebaseCore
import FirebaseFirestore

class AppDelegate: NSObject, UIApplicationDelegate {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Gallows", category: "Firebase")

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        do {
            try GallowsFirebase.configureIfNeeded()
            let settings = FirestoreSettings()
            settings.isPersistenceEnabled = true
            Firestore.firestore().settings = settings
        } catch {
            logger.error("Firebase configuration failed: \(error.localizedDescription, privacy: .public)")
        }

        return true
    }
}
