import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        NavigationStack {
            List(progress.achievements, id: \.id) { achievement in
                HStack(spacing: 14) {
                    Image(systemName: achievement.icon)
                        .font(.title2).foregroundStyle(achievement.isAchieved ? .yellow : .secondary)
                        .frame(width: 44, height: 44)
                        .background(.secondary.opacity(0.12), in: Circle())
                    VStack(alignment: .leading, spacing: 5) {
                        Text(achievement.title).font(.headline)
                        Text(achievement.description).font(.caption).foregroundStyle(.secondary)
                        ProgressView(value: achievement.progress)
                    }
                    Spacer()
                    Image(systemName: achievement.isAchieved ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(achievement.isAchieved ? .green : .secondary)
                }.padding(.vertical, 6)
            }
            .navigationTitle("Достижения")
        }
    }
}
