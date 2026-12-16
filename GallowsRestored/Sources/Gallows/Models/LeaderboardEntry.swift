import Foundation
import SwiftData

// MARK: - LeaderboardEntry
@Model
final class LeaderboardEntry: Identifiable, Codable, Equatable {
    var id: String
    var playerName: String
    var score: Int
    var words: Int
    var date: Date
    
    init(id: String = UUID().uuidString, playerName: String, score: Int, words: Int, date: Date = Date()) {
        self.id = id
        self.playerName = playerName
        self.score = score
        self.words = words
        self.date = date
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, playerName, score, words, date
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decode(String.self, forKey: .id),
            playerName: try container.decode(String.self, forKey: .playerName),
            score: try container.decode(Int.self, forKey: .score),
            words: try container.decode(Int.self, forKey: .words),
            date: try container.decode(Date.self, forKey: .date)
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(playerName, forKey: .playerName)
        try container.encode(score, forKey: .score)
        try container.encode(words, forKey: .words)
        try container.encode(date, forKey: .date)
    }

    static func == (lhs: LeaderboardEntry, rhs: LeaderboardEntry) -> Bool {
        lhs.id == rhs.id &&
        lhs.playerName == rhs.playerName &&
        lhs.score == rhs.score &&
        lhs.words == rhs.words &&
        lhs.date == rhs.date
    }
}

// MARK: - LeaderboardMetric
enum LeaderboardMetric: String, Codable, CaseIterable, Identifiable {
    case score = "score"
    case words = "words"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .score: return "Очки"
        case .words: return "Слова"
        }
    }
    
    var icon: String {
        switch self {
        case .score: return "star.fill"
        case .words: return "textformat.abc"
        }
    }
}