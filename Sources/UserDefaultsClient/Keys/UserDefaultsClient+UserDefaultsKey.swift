import Foundation

// Typed access through a ``UserDefaultsKey``. Built on ``UserDefaultsClient/codable(forKey:usingDecoder:)``,
// ``UserDefaultsClient/setCodable(_:forKey:usingEncoder:)`` and ``UserDefaultsClient/removeObject``, so it
// works with every client: live, mock, in-memory or failing.
extension UserDefaultsClient {
    /// Reads and JSON-decodes the value stored under `key`.
    ///
    /// Returns the key's default value when nothing is stored, or when the stored data can't be
    /// decoded. A decoding failure is logged.
    public func value<Value: Codable & Sendable>(for key: UserDefaultsKey<Value>) -> Value {
        do {
            let value: Value? = try codable(forKey: key.name)
            return value ?? key.defaultValue
        } catch {
            logger.error(
                "Failed to decode \(key.name, privacy: .public): \(String(describing: error), privacy: .public). Using default."
            )
            return key.defaultValue
        }
    }

    /// JSON-encodes `value` and stores it under `key`. An encoding failure is logged and
    /// leaves the stored value unchanged.
    public func set<Value: Codable & Sendable>(_ value: Value, for key: UserDefaultsKey<Value>) {
        do {
            try setCodable(value, forKey: key.name)
        } catch {
            logger.error(
                "Failed to encode \(key.name, privacy: .public): \(String(describing: error), privacy: .public)"
            )
        }
    }

    /// Removes the stored value for `key`, so the next read returns the default.
    public func removeValue<Value: Codable & Sendable>(for key: UserDefaultsKey<Value>) {
        removeObject(key.name)
    }
}
