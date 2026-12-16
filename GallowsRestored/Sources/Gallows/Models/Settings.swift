import Foundation
import SwiftData

// MARK: - Settings
@Model
final class Settings: Codable, Equatable {
    var fontSize: CGFloat
    var soundEnabled: Bool
    var vibrationEnabled: Bool
    var achievementBannersEnabled: Bool
    var autoSyncThemesEnabled: Bool
    
    init(
        fontSize: CGFloat = 17,
        soundEnabled: Bool = true,
        vibrationEnabled: Bool = true,
        achievementBannersEnabled: Bool = true,
        autoSyncThemesEnabled: Bool = true
    ) {
        self.fontSize = fontSize
        self.soundEnabled = soundEnabled
        self.vibrationEnabled = vibrationEnabled
        self.achievementBannersEnabled = achievementBannersEnabled
        self.autoSyncThemesEnabled = autoSyncThemesEnabled
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case fontSize, soundEnabled, vibrationEnabled
        case achievementBannersEnabled, autoSyncThemesEnabled
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            fontSize: try container.decode(CGFloat.self, forKey: .fontSize),
            soundEnabled: try container.decode(Bool.self, forKey: .soundEnabled),
            vibrationEnabled: try container.decode(Bool.self, forKey: .vibrationEnabled),
            achievementBannersEnabled: try container.decode(Bool.self, forKey: .achievementBannersEnabled),
            autoSyncThemesEnabled: try container.decode(Bool.self, forKey: .autoSyncThemesEnabled)
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(fontSize, forKey: .fontSize)
        try container.encode(soundEnabled, forKey: .soundEnabled)
        try container.encode(vibrationEnabled, forKey: .vibrationEnabled)
        try container.encode(achievementBannersEnabled, forKey: .achievementBannersEnabled)
        try container.encode(autoSyncThemesEnabled, forKey: .autoSyncThemesEnabled)
    }

    static func == (lhs: Settings, rhs: Settings) -> Bool {
        lhs.fontSize == rhs.fontSize &&
        lhs.soundEnabled == rhs.soundEnabled &&
        lhs.vibrationEnabled == rhs.vibrationEnabled &&
        lhs.achievementBannersEnabled == rhs.achievementBannersEnabled &&
        lhs.autoSyncThemesEnabled == rhs.autoSyncThemesEnabled
    }
}