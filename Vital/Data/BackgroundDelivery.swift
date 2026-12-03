import Foundation
import HealthKit

/// Hourly HealthKit background delivery for sleep, HRV and resting HR.
/// Nonisolated on purpose: HealthKit calls the observer handler on a background queue, so the
/// closure must not inherit main-actor isolation. The completion handler is ALWAYS called.
nonisolated enum BackgroundDelivery {
    /// Wraps HealthKit's completion block so it can cross into the main-actor refresh task.
    private nonisolated struct Completion: @unchecked Sendable {
        let call: () -> Void
    }

    static func register(onUpdate: @escaping @MainActor @Sendable () async -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let store = SharedHealthStore.store
        for type in HealthKitTypes.backgroundTypes {
            let query = HKObserverQuery(sampleType: type, predicate: nil) { _, completionHandler, error in
                let completion = Completion(call: completionHandler)
                guard error == nil else {
                    completion.call()
                    return
                }
                Task { @MainActor in
                    await onUpdate()
                    completion.call()
                }
            }
            store.execute(query)
            store.enableBackgroundDelivery(for: type, frequency: .hourly) { _, _ in }
        }
    }
}
