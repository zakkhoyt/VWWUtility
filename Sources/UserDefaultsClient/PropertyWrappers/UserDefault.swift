import Foundation

/// A property wrapper that reads and writes a value through a ``UserDefaultsClient``.
///
/// ```swift
/// struct Prefs {
///     @UserDefault(.volume) var volume
/// }
/// ```
///
/// - Important: Do not use this on stored properties of an `@Observable` class. The Observation
///   macro does not support property wrappers on observed stored properties, so changes would not
///   be observed. Use ``PersistedValue`` instead.
@propertyWrapper
public struct UserDefault<Value: Codable & Sendable>: Sendable {
    private let key: UserDefaultsKey<Value>
    private let client: UserDefaultsClient

    /// Creates the wrapper.
    /// - Parameters:
    ///   - key: The key to read and write.
    ///   - client: The storage. Defaults to the live standard `UserDefaults`.
    public init(_ key: UserDefaultsKey<Value>, client: UserDefaultsClient = .live(domain: .standard)) {
        self.key = key
        self.client = client
    }

    /// The stored value, or the key's default when nothing valid is stored.
    public var wrappedValue: Value {
        get { client.value(for: key) }
        nonmutating set { client.set(newValue, for: key) }
    }
}
