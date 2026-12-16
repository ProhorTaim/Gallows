import Foundation
import SwiftData

// MARK: - GameHistoryEntry
@Model
final class GameHistoryEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var result: Result
    var word: String
    var theme: String
    var score: Int
    var date: Date
    var incorrectCount: Int
    var hintsUsed: Int
    
    init(
        id: UUID = UUID(),
        result: Result,
        word: String,
        theme: String,
        score: Int,
        date: Date = Date(),
        incorrectCount: Int,
        hintsUsed: Int
    ) {
        self.id = id
        self.result = result
        self.word = word
        self.theme = theme
        self.score = score
        self.date = date
        self.incorrectCount = incorrectCount
        self.hintsUsed = hintsUsed
    }
    
    // MARK: - Result
    enum Result: String, Codable, CaseIterable {
        case win = "win"
        case lose = "lose"
        
        var displayName: String {
            switch self {
            case .win: return "Победа"
            case .lose: return "Поражение"
            }
        }
        
        var color: String {
            switch self {
            case .win: return "green"
            case .lose: return "red"
            }
        }
        
        var icon: String {
            switch self {
            case .win: return "checkmark.circle.fill"
            case .lose: return "xmark.circle.fill"
            }
        }
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, result, word, theme, score, date, incorrectCount, hintsUsed
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decode(UUID.self, forKey: .id),
            result: try container.decode(Result.self, forKey: .result),
            word: try container.decode(String.self, forKey: .word),
            theme: try container.decode(String.self, forKey: .theme),
            score: try container.decode(Int.self, forKey: .score),
            date: try container.decode(Date.self, forKey: .date),
            incorrectCount: try container.decode(Int.self, forKey: .incorrectCount),
            hintsUsed: try container.decode(Int.self, forKey: .hintsUsed)
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(result, forKey: .result)
        try container.encode(word, forKey: .word)
        try container.encode(theme, forKey: .theme)
        try container.encode(score, forKey: .score)
        try container.encode(date, forKey: .date)
        try container.encode(incorrectCount, forKey: .incorrectCount)
        try container.encode(hintsUsed, forKey: .hintsUsed)
    }

    static func == (lhs: GameHistoryEntry, rhs: GameHistoryEntry) -> Bool {
        lhs.id == rhs.id &&
        lhs.result == rhs.result &&
        lhs.word == rhs.word &&
        lhs.theme == rhs.theme &&
        lhs.score == rhs.score &&
        lhs.date == rhs.date &&
        lhs.incorrectCount == rhs.incorrectCount &&
        lhs.hintsUsed == rhs.hintsUsed
    }
}

// MARK: - ThemeCompletionSummary
struct ThemeCompletionSummary: Codable, Equatable {
    let theme: String
    let guessedWords: Int
    let totalWords: Int
    
    var progress: Double {
        guard totalWords > 0 else { return 0 }
        return Double(guessedWords) / Double(totalWords)
    }
    
    var isCompleted: Bool {
        progress >= 1.0 && totalWords > 0
    }
}