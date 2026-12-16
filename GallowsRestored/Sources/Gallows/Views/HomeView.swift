import SwiftUI

struct HomeView: View {
    @StateObject private var themeRepository = ThemeRepository.shared
    @State private var selectedTheme: GameTheme?
    @State private var selectsAllThemes = false
    @State private var showThemeSheet = false
    @State private var showGame = false
    @State private var showAccount = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer(minLength: 24)

                Image("AppIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 122, height: 122)
                    .accessibilityHidden(true)

                HomeWelcomeMessage()
                    .padding(.top, 30)
                    .padding(.horizontal, 40)

                Spacer(minLength: 44)

                HomeActions(
                    selectedThemeName: selectedTheme?.name,
                    selectsAllThemes: selectsAllThemes,
                    hasInstalledThemes: !themeRepository.installedThemes.isEmpty,
                    startGame: startGame,
                    chooseTheme: { showThemeSheet = true }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle("Виселица")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 20) {
                        Button {
                            showAccount = true
                        } label: {
                            Image(systemName: "person.crop.circle")
                        }
                        .accessibilityLabel("Профиль")

                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .accessibilityLabel("Настройки")
                    }
                    .font(.title2)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                }
            }
            .sheet(isPresented: $showThemeSheet) {
                ThemeSelectionView(
                    selectedTheme: $selectedTheme,
                    selectsAllThemes: $selectsAllThemes
                )
            }
            .navigationDestination(isPresented: $showGame) {
                if let selectedTheme {
                    GameView(theme: selectedTheme)
                }
            }
            .navigationDestination(isPresented: $showAccount) {
                AccountView()
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .task {
                await themeRepository.refreshIfNeeded()
            }
        }
    }

    private func startGame() {
        if selectsAllThemes {
            guard let theme = themeRepository.installedThemes.randomElement() else {
                showThemeSheet = true
                return
            }
            selectedTheme = theme
            showGame = true
        } else if selectedTheme != nil {
            showGame = true
        } else {
            showThemeSheet = true
        }
    }
}

private struct HomeWelcomeMessage: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Добро пожаловать")
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)
            Text("Выберите тему и начните отгадывать слова!")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
    }
}

private struct HomeActions: View {
    let selectedThemeName: String?
    let selectsAllThemes: Bool
    let hasInstalledThemes: Bool
    let startGame: () -> Void
    let chooseTheme: () -> Void

    private var selectedThemeSubtitle: String {
        if selectsAllThemes { return "Все темы" }
        if let selectedThemeName { return selectedThemeName }
        return hasInstalledThemes ? "Не выбрана" : "Темы не загружены"
    }

    var body: some View {
        VStack(spacing: 12) {
            Button(action: startGame) {
                Text("Начать игру")
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!hasInstalledThemes && selectedThemeName == nil)

            Button(action: chooseTheme) {
                VStack(spacing: 2) {
                    Text("Выбрать тему")
                        .font(.headline)
                        .foregroundStyle(.blue)
                    Text(selectedThemeSubtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 28))
            }
            .buttonStyle(.plain)
        }
    }
}
