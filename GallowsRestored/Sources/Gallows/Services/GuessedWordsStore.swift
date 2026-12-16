import Foundation

final class GuessedWordsStore {
    static let shared = GuessedWordsStore()
    private let url: URL

    private var dictionary: [String: [String]]

    private init() {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        url = directory.appendingPathComponent("guessed_words.json")
        if let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([String: [String]].self, from: data) {
            dictionary = saved
        } else {
            dictionary = [:]
        }
    }

    func contains(_ word: String, theme: String) -> Bool {
        dictionary[theme]?.contains(word) == true
    }

    func add(_ word: String, theme: String) {
        var words = dictionary[theme] ?? []
        if !words.contains(word) { words.append(word) }
        dictionary[theme] = words
        try? JSONEncoder().encode(dictionary).write(to: url, options: .atomic)
    }

    func reset(theme: String) {
        dictionary.removeValue(forKey: theme)
        try? JSONEncoder().encode(dictionary).write(to: url, options: .atomic)
    }

    func words(for theme: String) -> [String] { dictionary[theme] ?? [] }
    func all() -> [String: [String]] { dictionary }
}
