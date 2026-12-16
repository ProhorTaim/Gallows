import SwiftUI

struct ThemeSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.editMode) private var editMode
    @StateObject private var repository = ThemeRepository.shared
    @Binding var selectedTheme: GameTheme?
    @Binding var selectsAllThemes: Bool

    private var installedThemes: [GameTheme] {
        repository.installedThemes
    }

    private var availableThemes: [GameTheme] {
        repository.availableThemes
    }

    private var installedWordCount: Int {
        installedThemes.reduce(0) { $0 + $1.wordCount }
    }

    var body: some View {
        NavigationStack {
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
                if let installationError = repository.installationErrorMessage {
                    Section {
                        Label(installationError, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.secondary)
                    }
                }

                if repository.themes.isEmpty {
                    themeLoadState
                } else {
                    Section("Собрать из всех тем") {
                        Button {
                            selectsAllThemes = true
                            selectedTheme = nil
                            dismiss()
                        } label: {
                            HStack {
                                Text("Все темы")
                                Spacer()
                                Text(installedWordCount.formatted())
                                    .foregroundStyle(.secondary)
                                Image(systemName: selectsAllThemes ? "checkmark.circle.fill" : "checkmark.circle")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .disabled(installedThemes.isEmpty)
                    }

                    Section {
                        ForEach(installedThemes) { theme in
                            InstalledThemeRow(
                                theme: theme,
                                guessedCount: GuessedWordsStore.shared.words(for: theme.id).count,
                                action: { select(theme) }
                            )
                        }
                        .onDelete(perform: removeInstalledThemes)
                    } header: {
                        HStack {
                            Text("Установленные темы")
                            Spacer()
                            Button("Удалить все", action: removeAllInstalledThemes)
                                .disabled(installedThemes.isEmpty)
                        }
                    }

                    Section {
                        if availableThemes.isEmpty {
                            Text("Все темы установлены")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(availableThemes) { theme in
                                Button {
                                    repository.installTheme(theme.id)
                                } label: {
                                    HStack {
                                        Text(theme.name)
                                        Spacer()
                                        Image(systemName: "arrow.down.circle")
                                            .foregroundStyle(.blue)
                                    }
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Text("Доступные темы")
                            Spacer()
                            Button("Загрузить все", action: installAllAvailableThemes)
                                .disabled(availableThemes.isEmpty)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Выбрать тему")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    EditButton()
                }
            }
            .refreshable {
                await repository.refresh()
            }
            .task { await repository.refreshIfNeeded() }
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

    private func select(_ theme: GameTheme) {
        guard !isEditing else { return }
        selectedTheme = theme
        selectsAllThemes = false
        dismiss()
    }

    private var isEditing: Bool {
        editMode?.wrappedValue == .active
    }

    private func installAllAvailableThemes() {
        repository.installAllAvailableThemes()
    }

    private func removeInstalledThemes(at offsets: IndexSet) {
        for index in offsets {
            repository.removeTheme(installedThemes[index].id)
        }
    }

    private func removeAllInstalledThemes() {
        repository.removeAllThemes()
        selectedTheme = nil
        selectsAllThemes = false
    }
}

private struct InstalledThemeRow: View {
    let theme: GameTheme
    let guessedCount: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(theme.name)
                    .foregroundStyle(.blue)
                Spacer()
                Text("\(guessedCount)/\(theme.wordCount)")
                    .foregroundStyle(.secondary)
                Image(systemName: guessedCount >= theme.wordCount ? "checkmark.circle" : "checkmark.circle")
                    .foregroundStyle(guessedCount >= theme.wordCount ? .green : .blue)
            }
        }
    }
}
