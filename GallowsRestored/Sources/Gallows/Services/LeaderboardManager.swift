import Foundation
import Combine

final class LeaderboardManager: ObservableObject {
    static let shared = LeaderboardManager()

    @Published var globalTop: [LeaderboardEntry] = []
    @Published var localTop: [LeaderboardEntry] = []
    @Published var isLoading = false

    private let localStore = DataStore<LeaderboardEntry>(fileName: "leaderboard.json")

    private init() {
        localTop = localStore.load()
        globalTop = localTop
    }

    func record(score: Int, words: Int) {
        let entry = LeaderboardEntry(
            playerName: UserManager.shared.playerName,
            score: score,
            words: words
        )
        localTop.append(entry)
        localTop.sort { $0.score == $1.score ? $0.words > $1.words : $0.score > $1.score }
        localTop = Array(localTop.prefix(100))
        globalTop = localTop
        localStore.save(localTop)
    }

    func refresh() {
        isLoading = true
        localTop = localStore.load()
        globalTop = localTop
        isLoading = false
    }
}
