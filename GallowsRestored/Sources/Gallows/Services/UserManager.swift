import Foundation
import Combine

final class UserManager: ObservableObject {
    static let shared = UserManager()

    @Published var playerName: String {
        didSet { UserDefaults.standard.set(playerName, forKey: "Gallows.playerName") }
    }
    @Published var deviceID: String

    private init() {
        playerName = UserDefaults.standard.string(forKey: "Gallows.playerName") ?? "Игрок"
        if let stored = UserDefaults.standard.string(forKey: "Gallows.deviceID") {
            deviceID = stored
        } else {
            deviceID = UUID().uuidString
            UserDefaults.standard.set(deviceID, forKey: "Gallows.deviceID")
        }
    }
}
