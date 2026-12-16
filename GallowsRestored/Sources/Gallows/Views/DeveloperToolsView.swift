import SwiftUI

struct DeveloperToolsView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var showAchievementBanner = false

    var body: some View {
        Form {
            Toggle("Показывать уведомление достижения", isOn: $showAchievementBanner)
            Button("Тестовое достижение") { showAchievementBanner = true }
            Button("Проверить все звуки") {
                SoundPlayer.shared.play(.victory)
            }
        }
        .navigationTitle("Инструменты разработчика")
        .alert("Тестовое достижение", isPresented: $showAchievementBanner) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text("Проверка анимации системного баннера достижений.")
        }
    }
}
