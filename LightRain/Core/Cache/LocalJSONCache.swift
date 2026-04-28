import Foundation

/// Minimal encrypted-at-rest is not applied here; sensitive data minimization: cache only
/// materialized read models with TTL. Production should enable Data Protection file flags on directory.
actor LocalJSONCache {
    private let directory: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(subdirectory: String = "LightRainCache") {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        directory = base.appendingPathComponent(subdirectory, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func path(for key: String) -> URL {
        directory.appendingPathComponent("\(key).json")
    }

    func save<T: Encodable>(_ value: T, key: String) throws {
        let data = try encoder.encode(value)
        let url = path(for: key)
        try data.write(to: url, options: [.atomic])
        try FileManager.default.setAttributes(
            [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
            ofItemAtPath: url.path
        )
    }

    func load<T: Decodable>(_ type: T.Type, key: String) throws -> T? {
        let url = path(for: key)
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        return try decoder.decode(T.self, from: data)
    }

    func remove(key: String) {
        try? FileManager.default.removeItem(at: path(for: key))
    }
}
