import Foundation
import SwiftData

/// Builds the SwiftData container: local only, never CloudKit (health data stays on this iPhone).
enum PersistenceController {
    static var schema: Schema {
        Schema([UserProfile.self, DailyScoreCache.self, UnlockedMilestone.self])
    }

    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            groupContainer: .none,
            cloudKitDatabase: .none
        )
        if let container = try? ModelContainer(for: schema, configurations: [configuration]) {
            return container
        }
        // The store is a cache; if it cannot open, run from memory rather than fail to launch.
        let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, groupContainer: .none, cloudKitDatabase: .none)
        do {
            return try ModelContainer(for: schema, configurations: [fallback])
        } catch {
            fatalError("SwiftData in-memory container failed: \(error)")
        }
    }
}
