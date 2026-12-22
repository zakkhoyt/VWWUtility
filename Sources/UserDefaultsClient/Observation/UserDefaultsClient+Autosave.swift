import Foundation
import Observation

extension UserDefaultsClient {
    /// Saves the value that `observe` reads under `key`, and saves it again after every change to the
    /// observable state it reads, until the returned task is cancelled.
    ///
    /// Use it when another object owns the live value, such as a model whose settings the UI binds to.
    /// The model stays the one source of truth, and anything that changes it is saved:
    /// ```swift
    /// model.settings = client.value(for: .appSettings)          // restore at launch
    /// autosaveTask = client.autosave(.appSettings) { model.settings }
    /// ```
    /// Values come from Observation's `Observations` sequence. The first value is saved at once, and
    /// each later value once its change completes. Several changes made together are saved once, and a
    /// value equal to the last one saved is skipped.
    ///
    /// The task keeps whatever `observe` captures alive. Cancel it to stop saving.
    /// - Parameters:
    ///   - key: The key to save under.
    ///   - observe: Reads the value to save. Reads of `@Observable` properties in it decide when it runs again.
    /// - Returns: The task that saves. It runs until cancelled.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    @MainActor
    public func autosave<Value: Codable & Sendable & Equatable>(
        _ key: UserDefaultsKey<Value>,
        observing observe: @escaping @MainActor @Sendable () -> Value
    ) -> Task<Void, Never> {
        let client = self
        return Task { @MainActor in
            var saved: Value?
            for await value in Observations(observe) {
                guard value != saved else { continue }
                client.set(value, for: key)
                saved = value
            }
        }
    }
}
