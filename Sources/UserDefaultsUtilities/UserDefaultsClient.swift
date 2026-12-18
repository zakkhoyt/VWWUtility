import Foundation
import os

/// A small, mockable interface over `UserDefaults` that stores `Data`.
///
/// Use ``live(suiteName:)`` in apps and ``inMemory()`` in tests and previews. The typed
/// helpers (``value(for:)``, ``set(_:for:)``, ``removeValue(for:)``) store values as JSON.
public struct UserDefaultsClient: Sendable {
    /// Returns the data stored under a key, if any.
    public var data: @Sendable (_ key: String) -> Data?

    /// Stores data under a key.
    public var setData: @Sendable (_ data: Data, _ key: String) -> Void

    /// Removes whatever is stored under a key.
    public var remove: @Sendable (_ key: String) -> Void

    /// Creates a client from closures.
    public init(
        data: @escaping @Sendable (_ key: String) -> Data?,
        setData: @escaping @Sendable (_ data: Data, _ key: String) -> Void,
        remove: @escaping @Sendable (_ key: String) -> Void
    ) {
        self.data = data
        self.setData = setData
        self.remove = remove
    }
}

// MARK: - Implementations

extension UserDefaultsClient {
    /// A client backed by `UserDefaults`.
    ///
    /// `UserDefaults` is not `Sendable` in the SDK, so the client captures only the suite name
    /// (a `String`) and resolves the `UserDefaults` instance inside each call. `UserDefaults`
    /// documents its API as thread safe, and instances for the same suite share one backing store.
    /// - Parameter suiteName: The suite (for example an app group) to use, or `nil` for
    ///   `UserDefaults.standard`. If the suite cannot be opened, reads return `nil` and writes
    ///   are dropped (logged).
    public static func live(suiteName: String? = nil) -> Self {
        @Sendable func defaults() -> UserDefaults? {
            guard let suiteName else { return .standard }
            let defaults = UserDefaults(suiteName: suiteName)
            if defaults == nil {
                logger.error("Unable to open UserDefaults suite \(suiteName, privacy: .public)")
            }
            return defaults
        }
        return Self(
            data: { defaults()?.data(forKey: $0) },
            setData: { defaults()?.set($0, forKey: $1) },
            remove: { defaults()?.removeObject(forKey: $0) }
        )
    }

    /// A client backed by a lock-protected dictionary. Nothing is persisted. Use it for tests
    /// and previews. Copies of the client share the same storage.
    public static func inMemory() -> Self {
        let storage = OSAllocatedUnfairLock<[String: Data]>(initialState: [:])
        return Self(
            data: { key in storage.withLock { $0[key] } },
            setData: { data, key in storage.withLock { $0[key] = data } },
            remove: { key in storage.withLock { _ = $0.removeValue(forKey: key) } }
        )
    }
}

// MARK: - Typed helpers

extension UserDefaultsClient {
    static let logger = Logger(subsystem: "UserDefaultsUtilities", category: "UserDefaultsClient")

    /// Reads and JSON-decodes the value for `key`.
    ///
    /// Returns `key.defaultValue` when nothing is stored, or when decoding fails (the failure
    /// is logged). It never throws or crashes.
    public func value<Value: Codable & Sendable>(for key: UserDefaultsKey<Value>) -> Value {
        guard let data = data(key.name) else {
            return key.defaultValue
        }
        do {
            return try JSONDecoder().decode(Value.self, from: data)
        } catch {
            Self.logger.error(
                "Failed to decode \(key.name, privacy: .public): \(String(describing: error), privacy: .public). Using default."
            )
            return key.defaultValue
        }
    }

    /// JSON-encodes `value` and stores it under `key`. An encoding failure is logged and
    /// leaves the stored value unchanged.
    public func set<Value: Codable & Sendable>(_ value: Value, for key: UserDefaultsKey<Value>) {
        do {
            setData(try JSONEncoder().encode(value), key.name)
        } catch {
            Self.logger.error(
                "Failed to encode \(key.name, privacy: .public): \(String(describing: error), privacy: .public)"
            )
        }
    }

    /// Removes the stored value for `key`, so the next read returns the default.
    public func removeValue<Value: Codable & Sendable>(for key: UserDefaultsKey<Value>) {
        remove(key.name)
    }
}
