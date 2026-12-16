import SwiftUI

struct AccountView: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 90)).foregroundStyle(.secondary)
                        .padding(.top, 24)
                    Text(UserManager.shared.playerName).font(.title.bold())

                    NavigationLink("Прогресс тем") { ThemesProgressView() }
                        .frame(maxWidth:.infinity).frame(height:54)
                        .background(.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius:16))
                    NavigationLink("Достижения") { AchievementsView() }
                        .frame(maxWidth:.infinity).frame(height:54)
                        .background(.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius:16))
                    NavigationLink("Рейтинг") { RatingView() }
                        .frame(maxWidth:.infinity).frame(height:54)
                        .background(.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius:16))

                    VStack(alignment:.leading,spacing:12) {
                        StatRow(title:"Угадано слов",value:"\(progress.progress.guessedWords)")
                        StatRow(title:"Счёт",value:"\(progress.progress.score)")
                        StatRow(title:"Серия побед",value:"\(progress.progress.currentStreak)")
                        StatRow(title:"Макс. серия",value:"\(progress.progress.maxStreak)")
                    }.padding().background(.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius:16))
                }.padding()
            }.navigationTitle("Аккаунт")
        }
    }
}

private struct StatRow: View {
    let title: String
    let value: String
    var body: some View {
        HStack { Text(title); Spacer(); Text(value).bold() }
    }
}
