import Foundation
import Combine
import FirebaseCore
import FirebaseDatabase

struct GameTheme: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let words: [String]

    var wordCount: Int { words.count }

    static func decodeWords(_ encodedWords: String) throws -> [String] {
        let data = Data("[\(encodedWords)]".utf8)
        let words = try JSONDecoder().decode([String].self, from: data)
        guard !words.isEmpty, words.allSatisfy({ !$0.isEmpty }) else {
            throw ThemeRepositoryError.invalidThemeData
        }
        return words
    }
}

enum ThemeRepositoryError: LocalizedError {
    case missingFirebaseConfiguration
    case invalidThemeData

    var errorDescription: String? {
        switch self {
        case .missingFirebaseConfiguration:
            return "Firebase configuration is missing."
        case .invalidThemeData:
            return "Firebase returned a theme with invalid word data."
        }
    }
}

@MainActor
final class ThemeRepository: ObservableObject {
    static let shared = ThemeRepository()

    @Published private(set) var themes: [GameTheme] = []
    @Published private(set) var installedThemeIDs = Set<String>()
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var installationErrorMessage: String?
    @Published private(set) var isShowingCachedThemes = false
    @Published private(set) var hasLoaded = false

    private let cacheURL: URL
    private var didRestoreInstalledThemeIDs = false

    private init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Gallows", isDirectory: true)
        cacheURL = directory.appendingPathComponent("themes.json")
    }

    func refreshIfNeeded() async {
        guard !hasLoaded, !isLoading else { return }
        await refresh()
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        if themes.isEmpty {
            do {
                let cachedThemes = try loadCache()
                themes = cachedThemes
                initializeInstalledThemesIfNeeded(from: cachedThemes)
                isShowingCachedThemes = !themes.isEmpty
            } catch {
                errorMessage = error.localizedDescription
            }
        }

        do {
            try GallowsFirebase.configureIfNeeded()
            let snapshot = try await fetchThemes()
            let fetchedThemes = try Self.decode(snapshot: snapshot)
            themes = fetchedThemes
            initializeInstalledThemesIfNeeded(from: fetchedThemes)
            isShowingCachedThemes = false
            hasLoaded = true
            do {
                try saveCache(fetchedThemes)
            } catch {
                errorMessage = "Themes loaded, but the cache could not be saved: \(error.localizedDescription)"
            }
        } catch {
            errorMessage = error.localizedDescription
            isShowingCachedThemes = !themes.isEmpty
            hasLoaded = true
        }
    }

    var installedThemes: [GameTheme] {
        themes.filter { installedThemeIDs.contains($0.id) }
    }

    var availableThemes: [GameTheme] {
        themes.filter { !installedThemeIDs.contains($0.id) }
    }

    func installTheme(_ id: String) {
        guard themes.contains(where: { $0.id == id }) else { return }
        installedThemeIDs.insert(id)
        persistInstalledThemeIDs()
    }

    func installAllAvailableThemes() {
        installedThemeIDs.formUnion(availableThemes.map(\.id))
        persistInstalledThemeIDs()
    }

    func removeTheme(_ id: String) {
        installedThemeIDs.remove(id)
        persistInstalledThemeIDs()
    }

    func removeAllThemes() {
        installedThemeIDs.removeAll()
        persistInstalledThemeIDs()
    }

    static func decode(snapshot: DataSnapshot) throws -> [GameTheme] {
        var themes: [GameTheme] = []
        for case let child as DataSnapshot in snapshot.children {
            guard let encodedWords = child.value as? String else {
                throw ThemeRepositoryError.invalidThemeData
            }
            themes.append(
                GameTheme(
                    id: child.key,
                    name: child.key,
                    words: try GameTheme.decodeWords(encodedWords)
                )
            )
        }
        return themes
    }

    private func fetchThemes() async throws -> DataSnapshot {
        let reference = Database.database().reference(withPath: "themes")
        return try await withCheckedThrowingContinuation { continuation in
            reference.observeSingleEvent(of: .value) { snapshot in
                continuation.resume(returning: snapshot)
            } withCancel: { error in
                continuation.resume(throwing: error)
            }
        }
    }

    private func loadCache() throws -> [GameTheme] {
        guard FileManager.default.fileExists(atPath: cacheURL.path) else { return [] }
        let data = try Data(contentsOf: cacheURL)
        return try JSONDecoder().decode([GameTheme].self, from: data)
    }

    private func saveCache(_ themes: [GameTheme]) throws {
        try FileManager.default.createDirectory(
            at: cacheURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder().encode(themes)
        try data.write(to: cacheURL, options: .atomic)
    }

    private func initializeInstalledThemesIfNeeded(from themes: [GameTheme]) {
        guard !didRestoreInstalledThemeIDs, !themes.isEmpty else { return }
        didRestoreInstalledThemeIDs = true

        guard let data = UserDefaults.standard.data(forKey: "Gallows.installedThemeIDs") else {
            installedThemeIDs = Set(themes.map(\.id))
            persistInstalledThemeIDs()
            return
        }

        do {
            installedThemeIDs = Set(try JSONDecoder().decode([String].self, from: data))
        } catch {
            installationErrorMessage = "Installed themes could not be restored: \(error.localizedDescription)"
        }
    }

    private func persistInstalledThemeIDs() {
        do {
            let data = try JSONEncoder().encode(installedThemeIDs.sorted())
            UserDefaults.standard.set(data, forKey: "Gallows.installedThemeIDs")
            installationErrorMessage = nil
        } catch {
            installationErrorMessage = "Installed themes could not be saved: \(error.localizedDescription)"
        }
    }
}

enum GallowsFirebase {
    static func configureIfNeeded() throws {
        guard FirebaseApp.app() == nil else { return }
        guard let configurationURL = Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist")
            ?? packageResourceURL(),
              let options = FirebaseOptions(contentsOfFile: configurationURL.path) else {
            throw ThemeRepositoryError.missingFirebaseConfiguration
        }
        FirebaseApp.configure(options: options)
    }

    private static func packageResourceURL() -> URL? {
        #if SWIFT_PACKAGE
        Bundle.module.url(forResource: "GoogleService-Info", withExtension: "plist")
        #else
        nil
        #endif
    }
}
