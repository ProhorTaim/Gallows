import Foundation
import Combine
import FirebaseCore
import FirebaseDatabase

final class LeaderboardManager: ObservableObject {
    static let shared = LeaderboardManager()

    @Published private(set) var globalTop: [LeaderboardEntry] = []
    @Published private(set) var localTop: [LeaderboardEntry] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isShowingCachedResults = false

    private let localStore = DataStore<LeaderboardEntry>(fileName: "leaderboard.json")
    private let cacheURL: URL

    private init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Gallows", isDirectory: true)
        cacheURL = directory.appendingPathComponent("global-leaderboard.json")
        localTop = Self.sorted(localStore.load())

        do {
            globalTop = try loadGlobalCache()
            isShowingCachedResults = !globalTop.isEmpty
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func record(score: Int, words: Int) {
        let entry = LeaderboardEntry(
            id: UserManager.shared.deviceID,
            playerName: UserManager.shared.playerName,
            score: score,
            words: words
        )

        localTop.removeAll { $0.id == entry.id }
        localTop.append(entry)
        localTop = Self.sorted(localTop)
        localStore.save(localTop)

        do {
            try GallowsFirebase.configureIfNeeded()
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        let values: [String: Any] = [
            "id": entry.id,
            "playerName": entry.playerName,
            "score": entry.score,
            "words": entry.words,
            "date": entry.date.timeIntervalSince1970
        ]
        Database.database()
            .reference(withPath: "leaderboard")
            .child(entry.id)
            .setValue(values) { [weak self] error, _ in
                Task { @MainActor in
                    guard let self else { return }
                    if let error {
                        self.errorMessage = error.localizedDescription
                        return
                    }

                    self.errorMessage = nil
                    self.globalTop.removeAll { $0.id == entry.id }
                    self.globalTop.append(entry)
                    self.globalTop = Self.sorted(self.globalTop)
                    self.isShowingCachedResults = false
                    do {
                        try self.saveGlobalCache()
                    } catch {
                        self.errorMessage = "The rating was updated, but its cache could not be saved: \(error.localizedDescription)"
                    }
                }
            }
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try GallowsFirebase.configureIfNeeded()
            let entries = try await fetchGlobalEntries()
            globalTop = Self.sorted(entries)
            isShowingCachedResults = false
            do {
                try saveGlobalCache()
            } catch {
                errorMessage = "The rating loaded, but its cache could not be saved: \(error.localizedDescription)"
            }
        } catch {
            errorMessage = error.localizedDescription
            isShowingCachedResults = !globalTop.isEmpty
        }
    }

    private func fetchGlobalEntries() async throws -> [LeaderboardEntry] {
        let reference = Database.database().reference(withPath: "leaderboard")
        let snapshot = try await withCheckedThrowingContinuation { continuation in
            reference.observeSingleEvent(of: .value) { snapshot in
                continuation.resume(returning: snapshot)
            } withCancel: { error in
                continuation.resume(throwing: error)
            }
        } as DataSnapshot

        var entries: [LeaderboardEntry] = []
        for case let child as DataSnapshot in snapshot.children {
            entries.append(try Self.decode(child))
        }
        return entries
    }

    private static func decode(_ snapshot: DataSnapshot) throws -> LeaderboardEntry {
        guard
            let values = snapshot.value as? [String: Any],
            let playerName = values["playerName"] as? String,
            let score = integer(values["score"]),
            let words = integer(values["words"]),
            let timestamp = values["date"] as? NSNumber,
            timestamp.doubleValue.isFinite
        else {
            throw LeaderboardDataError.invalidEntry
        }

        let rawTimestamp = timestamp.doubleValue
        let seconds = rawTimestamp > 100_000_000_000 ? rawTimestamp / 1_000 : rawTimestamp
        return LeaderboardEntry(
            id: snapshot.key,
            playerName: playerName,
            score: score,
            words: words,
            date: Date(timeIntervalSince1970: seconds)
        )
    }

    private static func integer(_ value: Any?) -> Int? {
        guard let number = value as? NSNumber else { return nil }
        let value = number.doubleValue
        guard value.isFinite, value.rounded(.towardZero) == value else { return nil }
        return Int(exactly: value)
    }

    private static func sorted(_ entries: [LeaderboardEntry]) -> [LeaderboardEntry] {
        entries.sorted {
            if $0.score != $1.score { return $0.score > $1.score }
            if $0.words != $1.words { return $0.words > $1.words }
            return $0.date > $1.date
        }
    }

    private func loadGlobalCache() throws -> [LeaderboardEntry] {
        guard FileManager.default.fileExists(atPath: cacheURL.path) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode([LeaderboardEntry].self, from: Data(contentsOf: cacheURL))
    }

    private func saveGlobalCache() throws {
        try FileManager.default.createDirectory(
            at: cacheURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        try encoder.encode(globalTop).write(to: cacheURL, options: .atomic)
    }
}

private enum LeaderboardDataError: LocalizedError {
    case invalidEntry

    var errorDescription: String? {
        "Firebase returned a leaderboard entry with invalid data."
    }
}
