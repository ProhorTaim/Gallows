import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var progress: ProgressStore
    @AppStorage("Gallows.appearance") private var appearance = AppAppearanceMode.system.rawValue
    @State private var playerName = UserManager.shared.playerName

    var body: some View {
        Form {
            Section("Аккаунт") {
                TextField("Имя игрока", text: $playerName)
                    .onChange(of: playerName) { _, value in UserManager.shared.playerName = value }
            }
            Section("Внешний вид") {
                Picker("Оформление", selection: $appearance) {
                    ForEach(AppAppearanceMode.allCases) { mode in
                        Text(mode.displayName).tag(mode.rawValue)
                    }
                }
                VStack(alignment:.leading) {
                    Text("Размер шрифта")
                    Slider(value: $progress.settings.fontSize, in: 14...24)
                    Text("\(Int(progress.settings.fontSize)) pt").foregroundStyle(.secondary)
                }
            }
            Section("Звуки") {
                Toggle("Звуки", isOn: $progress.settings.soundEnabled)
                Toggle("Вибрация", isOn: $progress.settings.vibrationEnabled)
                Button("Звук победы") { SoundPlayer.shared.play(.victory) }
                Button("Звук поражения") { SoundPlayer.shared.play(.defeat) }
                Button("Звук клавиши") { SoundPlayer.shared.play(.keyPress) }
            }
            Section("Служебное") {
                Toggle("Баннеры достижений", isOn: $progress.settings.achievementBannersEnabled)
                Toggle("Синхронизировать темы", isOn: $progress.settings.autoSyncThemesEnabled)
                Button("Синхронизировать темы сейчас") { progress.save() }
                NavigationLink("Инструменты разработчика") { DeveloperToolsView() }
            }
        }
        .navigationTitle("Настройки")
        .onDisappear { progress.save() }
    }
}
