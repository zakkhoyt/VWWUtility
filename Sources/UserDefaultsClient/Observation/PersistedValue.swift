import Foundation
import Observation

/// An observable value that is loaded from, and written back to, `UserDefaults` on every change.
///
/// Bind SwiftUI directly to ``value``; changes are visible immediately and are persisted
/// synchronously:
/// ```swift
/// @Bindable var settings: PersistedValue<AppSettings>
/// Toggle("Meters", isOn: $settings.value.showMeters)
/// ```
/// Use a tolerant `init(from:)` on `Value` so settings saved by older app versions still decode
/// (see ``UserDefaultsKey``).
@MainActor
@Observable
public final class PersistedValue<Value: Codable & Sendable & Equatable> {
    /// The current value. Setting a different value writes it to the client.
    public var value: Value {
        didSet {
            guard value != oldValue else { return }
            client.set(value, for: key)
        }
    }

    @ObservationIgnored private let key: UserDefaultsKey<Value>
    @ObservationIgnored private let client: UserDefaultsClient

    /// Loads the stored value (or the key's default) from `client`.
    /// - Parameters:
    ///   - key: The key to load and save under.
    ///   - client: The storage. Defaults to the live standard `UserDefaults`.
    public init(key: UserDefaultsKey<Value>, client: UserDefaultsClient = .live(domain: .standard)) {
        self.key = key
        self.client = client
        self.value = client.value(for: key)
    }

    /// Restores the key's default value and persists it.
    public func reset() {
        value = key.defaultValue
        // `didSet` skips the write when already equal to the default, but stored data may differ
        // (e.g. corrupt data), so clear it explicitly.
        client.removeValue(for: key)
    }
}
