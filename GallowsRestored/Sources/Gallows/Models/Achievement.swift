import Foundation
import SwiftData

// MARK: - AchievementMetric
enum AchievementMetric: String, Codable, CaseIterable, Identifiable {
    case guessedWords = "guessedWords"
    case gamesPlayed = "gamesPlayed"
    case losses = "losses"
    case maxStreak = "maxStreak"
    case score = "score"
    case hintsUsed = "hintsUsed"
    case wordsWithoutMistake = "wordsWithoutMistake"
    case winsWithoutHints = "winsWithoutHints"
    case comebackWins = "comebackWins"
    case completedThemes = "completedThemes"
    case uniqueThemesPlayed = "uniqueThemesPlayed"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .guessedWords: return "Угаданных слов"
        case .gamesPlayed: return "Игр сыграно"
        case .losses: return "Поражений"
        case .maxStreak: return "Макс. серия побед"
        case .score: return "Очков"
        case .hintsUsed: return "Подсказок использовано"
        case .wordsWithoutMistake: return "Слов без ошибок"
        case .winsWithoutHints: return "Побед без подсказок"
        case .comebackWins: return "Побед после ошибок"
        case .completedThemes: return "Завершённых тем"
        case .uniqueThemesPlayed: return "Уникальных тем"
        }
    }
    
    var iconName: String {
        switch self {
        case .guessedWords: return "textformat.abc"
        case .gamesPlayed: return "gamecontroller"
        case .losses: return "xmark.circle"
        case .maxStreak: return "flame"
        case .score: return "star"
        case .hintsUsed: return "lightbulb"
        case .wordsWithoutMistake: return "checkmark.shield"
        case .winsWithoutHints: return "trophy"
        case .comebackWins: return "arrow.uturn.up"
        case .completedThemes: return "checkmark.seal"
        case .uniqueThemesPlayed: return "folder"
        }
    }
}

// MARK: - Achievement
@Model
final class Achievement: Identifiable, Equatable, Codable {
    var id: String
    var title: String
    @Attribute(originalName: "description") var details: String
    var icon: String
    var isAchieved: Bool
    var progress: Double
    var metric: AchievementMetric
    var threshold: Int
    
    init(id: String, title: String, description: String, icon: String, isAchieved: Bool, progress: Double, metric: AchievementMetric, threshold: Int) {
        self.id = id
        self.title = title
        self.details = description
        self.icon = icon
        self.isAchieved = isAchieved
        self.progress = progress
        self.metric = metric
        self.threshold = threshold
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, title, icon, isAchieved, progress, metric, threshold
        case details = "description"
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let title = try container.decode(String.self, forKey: .title)
        let description = try container.decode(String.self, forKey: .details)
        let icon = try container.decode(String.self, forKey: .icon)
        let isAchieved = try container.decode(Bool.self, forKey: .isAchieved)
        let progress = try container.decode(Double.self, forKey: .progress)
        let metric = try container.decode(AchievementMetric.self, forKey: .metric)
        let threshold = try container.decode(Int.self, forKey: .threshold)
        self.init(id: id, title: title, description: description, icon: icon, isAchieved: isAchieved, progress: progress, metric: metric, threshold: threshold)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(details, forKey: .details)
        try container.encode(icon, forKey: .icon)
        try container.encode(isAchieved, forKey: .isAchieved)
        try container.encode(progress, forKey: .progress)
        try container.encode(metric, forKey: .metric)
        try container.encode(threshold, forKey: .threshold)
    }

    static func == (lhs: Achievement, rhs: Achievement) -> Bool {
        lhs.id == rhs.id &&
        lhs.title == rhs.title &&
        lhs.details == rhs.details &&
        lhs.icon == rhs.icon &&
        lhs.isAchieved == rhs.isAchieved &&
        lhs.progress == rhs.progress &&
        lhs.metric == rhs.metric &&
        lhs.threshold == rhs.threshold
    }
}

// MARK: - Default Achievements
extension Achievement {
    static var allDefaultAchievements: [Achievement] {
        [
            Achievement(id: "first_win", title: "Первая победа", description: "Выиграйте свою первую игру", icon: "star.fill", isAchieved: false, progress: 0, metric: .gamesPlayed, threshold: 1),
            Achievement(id: "ten_wins", title: "Десять побед", description: "Выиграйте 10 игр", icon: "star.circle.fill", isAchieved: false, progress: 0, metric: .gamesPlayed, threshold: 10),
            Achievement(id: "fifty_wins", title: "Пятьдесят побед", description: "Выиграйте 50 игр", icon: "star.square.fill", isAchieved: false, progress: 0, metric: .gamesPlayed, threshold: 50),
            Achievement(id: "hundred_words", title: "Сотня слов", description: "Угадайте 100 слов", icon: "textformat.abc", isAchieved: false, progress: 0, metric: .guessedWords, threshold: 100),
            Achievement(id: "perfect_game", title: "Идеальная игра", description: "Выиграйте без единой ошибки", icon: "checkmark.seal.fill", isAchieved: false, progress: 0, metric: .wordsWithoutMistake, threshold: 1),
            Achievement(id: "no_hints_win", title: "Без подсказок", description: "Выиграйте не используя подсказки", icon: "lightbulb.slash.fill", isAchieved: false, progress: 0, metric: .winsWithoutHints, threshold: 1),
            Achievement(id: "comeback_king", title: "Король камбэков", description: "Выиграйте после 5 ошибок", icon: "arrow.uturn.up.circle.fill", isAchieved: false, progress: 0, metric: .comebackWins, threshold: 1),
            Achievement(id: "streak_five", title: "Серия из 5", description: "Выиграйте 5 игр подряд", icon: "flame.fill", isAchieved: false, progress: 0, metric: .maxStreak, threshold: 5),
            Achievement(id: "theme_master", title: "Мастер тем", description: "Завершите 5 тем", icon: "folder.fill.badge.checkmark", isAchieved: false, progress: 0, metric: .completedThemes, threshold: 5),
            Achievement(id: "explorer", title: "Исследователь", description: "Поиграйте в 10 разных темах", icon: "map.fill", isAchieved: false, progress: 0, metric: .uniqueThemesPlayed, threshold: 10),
            Achievement(id: "high_scorer", title: "Рекордсмен", description: "Наберите 10000 очков", icon: "trophy.fill", isAchieved: false, progress: 0, metric: .score, threshold: 10000),
        ]
    }
}