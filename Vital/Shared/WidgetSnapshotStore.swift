import Foundation

/// Reads and writes `WidgetSnapshot` as JSON in the App Group container.
/// Compiled into the app AND the widget extension; never touches HealthKit.
nonisolated enum WidgetSnapshotStore {
    static let fileName = "widget-snapshot.json"

    nonisolated enum StoreError: Error { case noContainer }

    static var fileURL: URL? {
        AppGroup.containerURL?.appendingPathComponent(fileName, isDirectory: false)
    }

    static func write(_ snapshot: WidgetSnapshot) throws {
        guard let url = fileURL else { throw StoreError.noContainer }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        let data = try encoder.encode(snapshot)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    static func read() -> WidgetSnapshot? {
        guard let url = fileURL, let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try? decoder.decode(WidgetSnapshot.self, from: data)
    }
}
