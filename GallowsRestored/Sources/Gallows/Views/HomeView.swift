import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var selectedTheme: GameTheme?
    @State private var showThemeSheet = false
    @State private var showGame = false
    @State private var showAccount = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Button { showAccount = true } label: {
                            Image(systemName: "person.circle.fill").font(.title2)
                        }
                        Button { showSettings = true } label: {
                            Image(systemName: "gearshape.fill").font(.title2)
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.trailing, 20)
                }

                Spacer()
                VStack(spacing: 16) {
                    Image(selectedTheme == nil ? "human" : "human")
                        .resizable().scaledToFit().frame(width: 230, height: 230)
                    Text("Добро пожаловать").font(.system(size: 30, weight: .bold))
                    Text("Выберите тему и начните\nотгадывать слова!")
                        .font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }

                Spacer()
                VStack(spacing: 12) {
                    Button {
                        guard let theme = selectedTheme else { showThemeSheet = true; return }
                        showGame = true
                    } label: {
                        Text("Начать игру").font(.title3.bold()).frame(maxWidth: .infinity).frame(height: 64)
                    }
                    .buttonStyle(.borderedProminent).tint(.blue)

                    Button {
                        showThemeSheet = true
                    } label: {
                        VStack(spacing: 2) {
                            Text("Выбрать тему").font(.title3.bold()).foregroundStyle(.blue)
                            Text(selectedTheme?.name ?? "Не выбрана").foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity).frame(height: 74)
                    }
                    .background(Color(uiColor: .secondarySystemBackground)).clipShape(RoundedRectangle(cornerRadius: 28))
                }
                .padding(.horizontal, 30).padding(.bottom, 18)
            }
            .navigationTitle("Виселица").navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showThemeSheet) { ThemeSelectionView(selectedTheme: $selectedTheme) }
            .navigationDestination(isPresented: $showGame) {
                if let theme = selectedTheme { GameView(theme: theme) }
            }
            .navigationDestination(isPresented: $showAccount) { AccountView() }
            .navigationDestination(isPresented: $showSettings) { SettingsView() }
        }
    }
}
