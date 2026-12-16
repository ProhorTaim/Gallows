import Foundation

final class DataStore<Item> {
    private let url: URL
    private let defaultValue: () -> [Item]
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(fileName: String, defaultValue: @escaping () -> [Item] = { [] }) {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        url = directory.appendingPathComponent(fileName)
        self.defaultValue = defaultValue
        encoder.dateEncodingStrategy = .secondsSince1970
        decoder.dateDecodingStrategy = .secondsSince1970
    }

    func load() -> [Item] where Item: Decodable {
        guard let data = try? Data(contentsOf: url),
              let value = try? decoder.decode([Item].self, from: data) else { return defaultValue() }
        return value
    }

    func save(_ items: [Item]) where Item: Encodable {
        try? encoder.encode(items).write(to: url, options: .atomic)
    }
}
