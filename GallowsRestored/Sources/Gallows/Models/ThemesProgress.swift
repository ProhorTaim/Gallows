import Foundation
import SwiftData

// MARK: - ThemesProgress
@Model
final class ThemesProgress: Codable, Equatable {
    var guessed: [String: [String]]  // theme -> [guessed words]
    var wordCounts: [String: Int]    // theme -> total words
    
    init(guessed: [String: [String]] = [:], wordCounts: [String: Int] = [:]) {
        self.guessed = guessed
        self.wordCounts = wordCounts
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case guessed, wordCounts
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            guessed: try container.decode([String: [String]].self, forKey: .guessed),
            wordCounts: try container.decode([String: Int].self, forKey: .wordCounts)
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(guessed, forKey: .guessed)
        try container.encode(wordCounts, forKey: .wordCounts)
    }
    
    // MARK: - Helpers
    func guessedWords(for theme: String) -> [String] {
        guessed[theme] ?? []
    }
    
    func totalWords(for theme: String) -> Int {
        wordCounts[theme] ?? 0
    }
    
    func guessedCount(for theme: String) -> Int {
        guessed[theme]?.count ?? 0
    }
    
    func progress(for theme: String) -> Double {
        let total = totalWords(for: theme)
        guard total > 0 else { return 0 }
        return Double(guessedCount(for: theme)) / Double(total)
    }
    
    func isCompleted(_ theme: String) -> Bool {
        progress(for: theme) >= 1.0 && totalWords(for: theme) > 0
    }
    
    func addGuessedWord(_ word: String, for theme: String) {
        if guessed[theme] == nil { guessed[theme] = [] }
        if !guessed[theme]!.contains(word) {
            guessed[theme]!.append(word)
        }
    }
    
    func setWordCount(_ count: Int, for theme: String) {
        wordCounts[theme] = count
    }
    
    func setWordCounts(_ counts: [String: Int]) {
        wordCounts = counts
    }

    func reset(theme: String) {
        guessed.removeValue(forKey: theme)
    }

    func mergeRemoteGuessed(_ remote: [String: [String]]) {
        for (theme, words) in remote {
            if guessed[theme] == nil { guessed[theme] = [] }
            for word in words {
                if !guessed[theme]!.contains(word) {
                    guessed[theme]!.append(word)
                }
            }
        }
    }

    static func == (lhs: ThemesProgress, rhs: ThemesProgress) -> Bool {
        lhs.guessed == rhs.guessed && lhs.wordCounts == rhs.wordCounts
    }
}