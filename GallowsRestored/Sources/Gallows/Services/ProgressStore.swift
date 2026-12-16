import Foundation
import Combine

final class ProgressStore: ObservableObject {
    static let shared = ProgressStore()

    @Published var progress = GameProgress()
    @Published var history: [GameHistoryEntry] = []
    @Published var achievements: [Achievement] = Achievement.allDefaultAchievements
    @Published var themes = ThemesProgress()
    @Published var settings = Settings()

    private let progressURL: URL
    private let historyURL: URL
    private let achievementsURL: URL
    private let themesURL: URL
    private let settingsURL: URL

    private init() {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        progressURL = directory.appendingPathComponent("progress.json")
        historyURL = directory.appendingPathComponent("history.json")
        achievementsURL = directory.appendingPathComponent("achievements.json")
        themesURL = directory.appendingPathComponent("themes.json")
        settingsURL = directory.appendingPathComponent("settings.json")
        load()
    }

    func recordWin(
        word: String,
        theme: GameTheme,
        incorrectCount: Int,
        hintCount: Int,
        letterHintsUsed: Int,
        wordHintsUsed: Int
    ) {
        objectWillChange.send()
        let themeWasIncomplete = !themes.isCompleted(theme.id)
        let themeWasUnplayed = !themes.guessed.keys.contains(theme.id)
        let roundScore = progress.recordWin(
            incorrectCount: incorrectCount,
            letterHintsUsed: letterHintsUsed,
            wordHintsUsed: wordHintsUsed,
            isNewTheme: themeWasIncomplete && themes.guessedCount(for: theme.id) + 1 == theme.wordCount
        )
        if themeWasUnplayed { progress.addUniqueTheme() }
        progress.addGuessedWords(1)
        progress.addHintsUsed(hintCount)
        themes.addGuessedWord(word, for: theme.id)
        themes.setWordCount(theme.wordCount, for: theme.id)
        history.insert(GameHistoryEntry(result: .win, word: word, theme: theme.name, score: roundScore, incorrectCount: incorrectCount, hintsUsed: hintCount), at: 0)
        LeaderboardManager.shared.record(score: progress.score, words: progress.guessedWords)
        updateAchievements()
        save()
    }

    func recordLoss(word: String, theme: GameTheme, hintCount: Int) {
        objectWillChange.send()
        progress.recordLoss()
        progress.addHintsUsed(hintCount)
        history.insert(GameHistoryEntry(result: .lose, word: word, theme: theme.name, score: 0, incorrectCount: 6, hintsUsed: hintCount), at: 0)
        updateAchievements()
        save()
    }

    func resetThemeProgress(_ themeID: String) {
        objectWillChange.send()
        themes.reset(theme: themeID)
        GuessedWordsStore.shared.reset(theme: themeID)
        save()
    }

    func updateAchievements() {
        for achievement in achievements {
            let value: Int
            switch achievement.metric {
            case .guessedWords: value = progress.guessedWords
            case .gamesPlayed: value = progress.gamesPlayed
            case .losses: value = progress.losses
            case .maxStreak: value = progress.maxStreak
            case .score: value = progress.score
            case .hintsUsed: value = progress.hintsUsed
            case .wordsWithoutMistake: value = progress.wordsWithoutMistake
            case .winsWithoutHints: value = progress.winsWithoutHints
            case .comebackWins: value = progress.comebackWins
            case .completedThemes: value = progress.completedThemes
            case .uniqueThemesPlayed: value = progress.uniqueThemesPlayed
            }
            achievement.progress = Double(min(value, achievement.threshold)) / Double(achievement.threshold)
            if value >= achievement.threshold { achievement.isAchieved = true }
        }
    }

    func save() {
        let encoder = JSONEncoder()
        try? encoder.encode(progress).write(to: progressURL, options: .atomic)
        try? encoder.encode(history).write(to: historyURL, options: .atomic)
        try? encoder.encode(achievements).write(to: achievementsURL, options: .atomic)
        try? encoder.encode(themes).write(to: themesURL, options: .atomic)
        try? encoder.encode(settings).write(to: settingsURL, options: .atomic)
    }

    private func load() {
        let decoder = JSONDecoder()
        if let data = try? Data(contentsOf: progressURL), let value = try? decoder.decode(GameProgress.self, from: data) { progress = value }
        if let data = try? Data(contentsOf: historyURL), let value = try? decoder.decode([GameHistoryEntry].self, from: data) { history = value }
        if let data = try? Data(contentsOf: achievementsURL), let value = try? decoder.decode([Achievement].self, from: data) { achievements = value }
        if let data = try? Data(contentsOf: themesURL), let value = try? decoder.decode(ThemesProgress.self, from: data) { themes = value }
        if let data = try? Data(contentsOf: settingsURL), let value = try? decoder.decode(Settings.self, from: data) { settings = value }
    }
}
