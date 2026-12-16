import SwiftUI

struct GuessedWordsView: View {
    let theme: GameTheme?

    @StateObject private var repository = ThemeRepository.shared
    @State private var searchText = ""

    private var sections: [GuessedWordSection] {
        let allWords = GuessedWordsStore.shared.all()
        let values = theme.map { [$0.id: allWords[$0.id] ?? []] } ?? allWords

        return values
            .map { id, words in
                let filteredWords = words
                    .filter { searchText.isEmpty || $0.localizedStandardContains(searchText) }
                    .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
                let name = repository.themes.first(where: { $0.id == id })?.name ?? id
                return GuessedWordSection(id: id, title: name, words: filteredWords)
            }
            .filter { !$0.words.isEmpty }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    var body: some View {
        List {
            if sections.isEmpty {
                ContentUnavailableView(
                    searchText.isEmpty ? "Нет угаданных слов" : "Ничего не найдено",
                    systemImage: searchText.isEmpty ? "text.book.closed" : "magnifyingglass"
                )
            } else {
                ForEach(sections) { section in
                    Section(section.title) {
                        ForEach(section.words, id: \.self) { word in
                            Text(word)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(theme?.name ?? "Угаданные слова")
        .searchable(text: $searchText, prompt: "Поиск")
        .task {
            if theme == nil {
                await repository.refreshIfNeeded()
            }
        }
    }
}

private struct GuessedWordSection: Identifiable {
    let id: String
    let title: String
    let words: [String]
}
