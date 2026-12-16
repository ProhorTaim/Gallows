import Foundation
import SwiftData

// MARK: - GameProgress
@Model
final class GameProgress: Codable, Equatable {
    var guessedWords: Int
    var score: Int
    var gamesPlayed: Int
    var losses: Int
    var hintsUsed: Int
    var currentStreak: Int
    var maxStreak: Int
    var wordsWithoutMistake: Int
    var winsWithoutHints: Int
    var comebackWins: Int
    var completedThemes: Int
    var uniqueThemesPlayed: Int
    
    init(
        guessedWords: Int = 0,
        score: Int = 0,
        gamesPlayed: Int = 0,
        losses: Int = 0,
        hintsUsed: Int = 0,
        currentStreak: Int = 0,
        maxStreak: Int = 0,
        wordsWithoutMistake: Int = 0,
        winsWithoutHints: Int = 0,
        comebackWins: Int = 0,
        completedThemes: Int = 0,
        uniqueThemesPlayed: Int = 0
    ) {
        self.guessedWords = guessedWords
        self.score = score
        self.gamesPlayed = gamesPlayed
        self.losses = losses
        self.hintsUsed = hintsUsed
        self.currentStreak = currentStreak
        self.maxStreak = maxStreak
        self.wordsWithoutMistake = wordsWithoutMistake
        self.winsWithoutHints = winsWithoutHints
        self.comebackWins = comebackWins
        self.completedThemes = completedThemes
        self.uniqueThemesPlayed = uniqueThemesPlayed
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case guessedWords, score, gamesPlayed, losses, hintsUsed
        case currentStreak, maxStreak, wordsWithoutMistake
        case winsWithoutHints, comebackWins, completedThemes, uniqueThemesPlayed
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            guessedWords: try container.decode(Int.self, forKey: .guessedWords),
            score: try container.decode(Int.self, forKey: .score),
            gamesPlayed: try container.decode(Int.self, forKey: .gamesPlayed),
            losses: try container.decode(Int.self, forKey: .losses),
            hintsUsed: try container.decode(Int.self, forKey: .hintsUsed),
            currentStreak: try container.decode(Int.self, forKey: .currentStreak),
            maxStreak: try container.decode(Int.self, forKey: .maxStreak),
            wordsWithoutMistake: try container.decode(Int.self, forKey: .wordsWithoutMistake),
            winsWithoutHints: try container.decode(Int.self, forKey: .winsWithoutHints),
            comebackWins: try container.decode(Int.self, forKey: .comebackWins),
            completedThemes: try container.decode(Int.self, forKey: .completedThemes),
            uniqueThemesPlayed: try container.decode(Int.self, forKey: .uniqueThemesPlayed)
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(guessedWords, forKey: .guessedWords)
        try container.encode(score, forKey: .score)
        try container.encode(gamesPlayed, forKey: .gamesPlayed)
        try container.encode(losses, forKey: .losses)
        try container.encode(hintsUsed, forKey: .hintsUsed)
        try container.encode(currentStreak, forKey: .currentStreak)
        try container.encode(maxStreak, forKey: .maxStreak)
        try container.encode(wordsWithoutMistake, forKey: .wordsWithoutMistake)
        try container.encode(winsWithoutHints, forKey: .winsWithoutHints)
        try container.encode(comebackWins, forKey: .comebackWins)
        try container.encode(completedThemes, forKey: .completedThemes)
        try container.encode(uniqueThemesPlayed, forKey: .uniqueThemesPlayed)
    }
    
    // MARK: - Helpers
    func recordWin(
        incorrectCount: Int,
        letterHintsUsed: Int,
        wordHintsUsed: Int,
        isNewTheme: Bool = false
    ) -> Int {
        gamesPlayed += 1
        currentStreak += 1
        maxStreak = max(maxStreak, currentStreak)
        let roundScore = calculateScore(
            incorrectCount: incorrectCount,
            letterHintsUsed: letterHintsUsed,
            wordHintsUsed: wordHintsUsed
        )
        score += roundScore
        
        if incorrectCount == 0 { wordsWithoutMistake += 1 }
        if letterHintsUsed == 0 && wordHintsUsed == 0 { winsWithoutHints += 1 }
        if incorrectCount >= 5 { comebackWins += 1 }
        if isNewTheme { completedThemes += 1 }
        return roundScore
    }
    
    func recordLoss() {
        gamesPlayed += 1
        losses += 1
        currentStreak = 0
    }
    
    func addGuessedWords(_ count: Int) {
        guessedWords += count
    }
    
    func addHintsUsed(_ count: Int) {
        hintsUsed += count
    }
    
    func addUniqueTheme() {
        uniqueThemesPlayed += 1
    }
    
    private func calculateScore(incorrectCount: Int, letterHintsUsed: Int, wordHintsUsed: Int) -> Int {
        var baseScore = 100
        baseScore -= incorrectCount * 10
        baseScore -= letterHintsUsed * 5
        baseScore -= wordHintsUsed * 20
        return max(baseScore, 10)
    }

    static func == (lhs: GameProgress, rhs: GameProgress) -> Bool {
        lhs.guessedWords == rhs.guessedWords &&
        lhs.score == rhs.score &&
        lhs.gamesPlayed == rhs.gamesPlayed &&
        lhs.losses == rhs.losses &&
        lhs.hintsUsed == rhs.hintsUsed &&
        lhs.currentStreak == rhs.currentStreak &&
        lhs.maxStreak == rhs.maxStreak &&
        lhs.wordsWithoutMistake == rhs.wordsWithoutMistake &&
        lhs.winsWithoutHints == rhs.winsWithoutHints &&
        lhs.comebackWins == rhs.comebackWins &&
        lhs.completedThemes == rhs.completedThemes &&
        lhs.uniqueThemesPlayed == rhs.uniqueThemesPlayed
    }
}