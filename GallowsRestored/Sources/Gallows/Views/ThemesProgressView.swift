import SwiftUI

struct ThemesProgressView: View {
    @EnvironmentObject private var progress: ProgressStore
    @StateObject private var repository = ThemeRepository.shared
    @State private var themeToResetID: String?
    @State private var isShowingResetDialog = false

    private var totalGuessedCount: Int {
        repository.themes.reduce(0) { $0 + progress.themes.guessedCount(for: $1.id) }
    }

    private var totalWordCount: Int {
        repository.themes.reduce(0) { $0 + $1.wordCount }
    }

    var body: some View {
        List {
            if repository.isShowingCachedThemes {
                Section {
                    Label("Офлайн-копия тем", systemImage: "wifi.slash")
                    if let errorMessage = repository.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            } else if let errorMessage = repository.errorMessage, !repository.themes.isEmpty {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.secondary)
                }
            }

            if repository.themes.isEmpty {
                themeLoadState
            } else {
                Section("Все темы") {
                    ProgressSummaryRow(
                        guessedCount: totalGuessedCount,
                        wordCount: totalWordCount
                    )
                    NavigationLink("Все угаданные слова") {
                        GuessedWordsView(theme: nil)
                    }
                }

                ForEach(repository.themes) { theme in
                    let guessedCount = progress.themes.guessedCount(for: theme.id)
                    Section(theme.name) {
                        ProgressSummaryRow(
                            guessedCount: guessedCount,
                            wordCount: theme.wordCount
                        )
                        NavigationLink("Угаданные слова") {
                            GuessedWordsView(theme: theme)
                        }
                        Button("Сбросить тему", role: .destructive) {
                            themeToResetID = theme.id
                            isShowingResetDialog = true
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Прогресс по темам")
        .refreshable { await repository.refresh() }
        .task { await repository.refreshIfNeeded() }
        .confirmationDialog(
            "Сбросить прогресс темы?",
            isPresented: $isShowingResetDialog,
            titleVisibility: .visible
        ) {
            Button("Сбросить тему", role: .destructive) {
                if let themeToResetID {
                    progress.resetThemeProgress(themeToResetID)
                }
                themeToResetID = nil
            }
            Button("Отмена", role: .cancel) {
                themeToResetID = nil
            }
        }
    }

    @ViewBuilder
    private var themeLoadState: some View {
        if repository.isLoading {
            Section {
                HStack {
                    Spacer()
                    ProgressView("Загрузка тем")
                    Spacer()
                }
            }
        } else if let errorMessage = repository.errorMessage {
            Section {
                Text(errorMessage)
                    .foregroundStyle(.secondary)
                Button("Повторить") {
                    Task { await repository.refresh() }
                }
            }
        } else {
            Section {
                Text("Темы не найдены")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct ProgressSummaryRow: View {
    let guessedCount: Int
    let wordCount: Int

    private var progressValue: Double {
        guard wordCount > 0 else { return 0 }
        return min(Double(guessedCount) / Double(wordCount), 1)
    }

    var body: some View {
        HStack(spacing: 16) {
            Text("Прогресс: \(guessedCount)/\(wordCount)")
            Spacer(minLength: 12)
            ProgressView(value: progressValue)
                .frame(maxWidth: 120)
        }
        .padding(.vertical, 4)
    }
}
