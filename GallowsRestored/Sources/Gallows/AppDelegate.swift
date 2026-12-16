import UIKit
import FirebaseCore
import FirebaseFirestore
import FirebaseDatabase

class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        if Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil,
           FirebaseApp.app() == nil {
            FirebaseApp.configure()

            let settings = FirestoreSettings()
            settings.isPersistenceEnabled = true
            Firestore.firestore().settings = settings
        }
        
        return true
    }
}
