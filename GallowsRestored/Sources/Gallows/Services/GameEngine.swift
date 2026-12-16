import Foundation
import Combine

@MainActor
final class GameEngine: ObservableObject {
    @Published private(set) var currentTheme: GameTheme?
    @Published private(set) var currentWord = ""
    @Published private(set) var guessedLetters = Set<Character>()
    @Published private(set) var incorrectLetters = Set<Character>()
    @Published private(set) var hintsUsed = 0
    @Published private(set) var letterHintsUsed = 0
    @Published private(set) var wordHintsUsed = 0
    @Published private(set) var score = 100

    var maximumErrors = 6
    var incorrectCount: Int { incorrectLetters.count }
    var isWon: Bool { !currentWord.isEmpty && Set(currentWord).subtracting([" "]).isSubset(of: guessedLetters) }
    var isLost: Bool { incorrectCount >= maximumErrors }
    var maskedWord: String {
        currentWord.map { guessedLetters.contains($0) ? String($0) : "_" }.joined(separator: " ")
    }

    func start(theme: GameTheme, word: String? = nil) {
        currentTheme = theme
        let unplayed = theme.words.filter { !GuessedWordsStore.shared.contains($0, theme: theme.id) }
        let pool = unplayed.isEmpty ? theme.words : unplayed
        currentWord = word.flatMap { theme.words.contains($0) ? $0 : nil }
            ?? pool.randomElement()
            ?? theme.words.first
            ?? ""
        resetRound()
    }

    func startRandom(themes: [GameTheme]) {
        guard let theme = themes.randomElement() else { return }
        start(theme: theme)
    }

    func guess(_ letter: Character) {
        guard !isWon, !isLost, letter.isLetter, !guessedLetters.contains(letter) else { return }
        guessedLetters.insert(letter)
        if !currentWord.contains(letter) {
            incorrectLetters.insert(letter)
        }
        calculateScore()
    }

    func revealLetter() {
        guard hintsUsed < 4, let letter = currentWord.first(where: { !guessedLetters.contains($0) }) else { return }
        guessedLetters.insert(letter)
        hintsUsed += 1
        letterHintsUsed += 1
        calculateScore()
    }

    func revealWord() {
        guard hintsUsed < 4, !currentWord.isEmpty else { return }
        for letter in currentWord { guessedLetters.insert(letter) }
        hintsUsed += 1
        wordHintsUsed += 1
        calculateScore()
    }

    private func resetRound() {
        guessedLetters = []
        incorrectLetters = []
        hintsUsed = 0
        letterHintsUsed = 0
        wordHintsUsed = 0
        calculateScore()
    }

    private func calculateScore() {
        score = max(100 - incorrectCount * 10 - letterHintsUsed * 5 - wordHintsUsed * 20, 10)
    }
}
