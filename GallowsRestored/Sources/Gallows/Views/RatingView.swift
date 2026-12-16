import SwiftUI

struct RatingView: View {
    @StateObject private var leaderboard = LeaderboardManager.shared
    @State private var metric: LeaderboardMetric = .score

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Метрика", selection: $metric) {
                    ForEach(LeaderboardMetric.allCases) { item in
                        Text(item.displayName).tag(item)
                    }
                }.pickerStyle(.segmented).padding()

                List(Array(leaderboard.globalTop.enumerated()), id: \.element.id) { index, entry in
                    HStack {
                        Text("\(index + 1)").foregroundStyle(.secondary).frame(width:28)
                        VStack(alignment:.leading) {
                            Text(entry.playerName).bold()
                            Text(metric == .score ? "\(entry.score) очков" : "\(entry.words) слов")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(metric == .score ? "\(entry.score)" : "\(entry.words)").bold()
                    }
                }
            }
            .navigationTitle("Рейтинг")
            .refreshable { leaderboard.refresh() }
        }
    }
}
