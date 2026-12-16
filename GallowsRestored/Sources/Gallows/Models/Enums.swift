import Foundation
import SwiftUI

// MARK: - ActiveGameModal
enum ActiveGameModal: Hashable, Identifiable {
    case win
    case lose
    case themeCompleted
    
    var id: String {
        switch self {
        case .win: return "win"
        case .lose: return "lose"
        case .themeCompleted: return "themeCompleted"
        }
    }
}

// MARK: - GameSound
enum GameSound: String, Codable, CaseIterable, Identifiable {
    case keyPress = "key_press_click"
    case success = "payment_success"
    case defeat = "fail"
    case fail = "payment_failure"
    case victory = "victory"
    
    var id: String { rawValue }
    
    var fileName: String { rawValue }
    var fileExtension: String { "caf" }
}

// MARK: - AppAppearanceMode
enum AppAppearanceMode: String, Codable, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .system: return "Системная"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
    
    var icon: String {
        switch self {
        case .system: return "iphone.gen3.radiowaves.left.and.right"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
}

// MARK: - AccountDestination
enum AccountDestination: String, Codable, CaseIterable, Identifiable, Hashable {
    case themesProgress = "themesProgress"
    case achievements = "achievements"
    case rating = "rating"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .themesProgress: return "Прогресс тем"
        case .achievements: return "Достижения"
        case .rating: return "Рейтинг"
        }
    }
    
    var icon: String {
        switch self {
        case .themesProgress: return "chart.bar.fill"
        case .achievements: return "trophy.fill"
        case .rating: return "list.number"
        }
    }
}