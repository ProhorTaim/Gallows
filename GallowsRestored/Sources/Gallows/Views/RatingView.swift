import SwiftUI

struct RatingView: View {
    @EnvironmentObject private var progress: ProgressStore
    @StateObject private var leaderboard = LeaderboardManager.shared
    @State private var metric: LeaderboardMetric = .score

    private var bestEntry: LeaderboardEntry? {
        leaderboard.localTop.first
    }

    private var bestScore: Int {
        max(progress.progress.score, bestEntry?.score ?? 0)
    }

    private var bestWords: Int {
        guard let bestEntry, bestEntry.score > progress.progress.score else {
            return progress.progress.guessedWords
        }
        return bestEntry.words
    }

    private var rankedEntries: [LeaderboardEntry] {
        leaderboard.globalTop.sorted {
            let firstValue = metric == .score ? $0.score : $0.words
            let secondValue = metric == .score ? $1.score : $1.words
            if firstValue != secondValue { return firstValue > secondValue }
            if $0.score != $1.score { return $0.score > $1.score }
            return $0.date > $1.date
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    RatingSectionTitle(title: "Текущий результат")
                    RatingSummaryCard(
                        symbol: "person.fill",
                        tint: .blue,
                        score: progress.progress.score,
                        words: progress.progress.guessedWords
                    )

                    RatingSectionTitle(title: "Ваш лучший результат")
                    RatingSummaryCard(
                        symbol: "crown.fill",
                        tint: .yellow,
                        score: bestScore,
                        words: bestWords
                    )
                    if progress.progress.score >= (bestEntry?.score ?? 0) {
                        Text("Вы достигли своего рекорда по очкам!")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    RatingSectionTitle(title: "Мировой топ")
                    Picker("Метрика", selection: $metric) {
                        ForEach(LeaderboardMetric.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    leaderboardContent
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Рейтинг")
            .refreshable { await leaderboard.refresh() }
            .task { await leaderboard.refresh() }
        }
    }

    @ViewBuilder
    private var leaderboardContent: some View {
        VStack(spacing: 0) {
            if leaderboard.isLoading && leaderboard.globalTop.isEmpty {
                ProgressView("Загрузка рейтинга")
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else if rankedEntries.isEmpty {
                ContentUnavailableView(
                    leaderboard.errorMessage == nil ? "Рейтинг пока пуст" : "Рейтинг недоступен",
                    systemImage: leaderboard.errorMessage == nil ? "list.number" : "wifi.slash",
                    description: leaderboard.errorMessage.map { Text($0) }
                )
                .frame(maxWidth: .infinity, minHeight: 150)
            } else {
                if leaderboard.isShowingCachedResults {
                    Label("Сохранённая копия", systemImage: "wifi.slash")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 12)
                }
                if let errorMessage = leaderboard.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 4)
                }
                ForEach(Array(rankedEntries.enumerated()), id: \.element.id) { index, entry in
                    LeaderboardRow(entry: entry, rank: index + 1, metric: metric)
                    if index < rankedEntries.count - 1 {
                        Divider().padding(.leading, 60)
                    }
                }
            }
        }
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 28))
    }
}

private struct RatingSectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title2)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct RatingSummaryCard: View {
    let symbol: String
    let tint: Color
    let score: Int
    let words: Int

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(tint, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text("\(score) очков")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                Text("Слов: \(words)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 28))
    }
}

private struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    let rank: Int
    let metric: LeaderboardMetric

    private var scoreSummary: String {
        "\(entry.score) очков · \(entry.words) слов"
    }

    var body: some View {
        HStack(spacing: 16) {
            Text(rank.formatted())
                .font(.title2.weight(.semibold))
                .foregroundStyle(rank == 1 ? .yellow : .primary)
                .frame(minWidth: 32, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.playerName)
                    .font(.headline)
                Text(metric == .score ? scoreSummary : "\(entry.words) слов · \(entry.score) очков")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            Text(entry.date, style: .relative)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
    }
}
