import Foundation
import os

extension UserDefaultsClient {
    public static var noOp: Self {
        UserDefaultsClient(
            object: { _ in },
            set: { _, _ in },
            removeObject: { _ in },
            string: { _ in nil },
            array: { _ in nil },
            dictionary: { _ in nil },
            data: { _ in nil },
            stringArray: { _ in nil },
            integer: { _ in 0 },
            float: { _ in 0 },
            double: { _ in 0 },
            bool: { _ in false },
            url: { _ in nil },
            setInt: { _, _ in },
            setFloat: { _, _ in },
            setDouble: { _, _ in },
            setBool: { _, _ in },
            setURL: { _, _ in },
            dictionaryRepresentation: { [:] }
        )
    }
    
    public static var mock: Self {
        UserDefaultsClient(
            object: { _ in },
            set: { _, _ in },
            removeObject: { _ in },
            string: { _ in nil },
            array: { _ in nil },
            dictionary: { _ in nil },
            data: { _ in nil },
            stringArray: { _ in nil },
            integer: { _ in 0 },
            float: { _ in 0 },
            double: { _ in 0 },
            bool: { _ in false },
            url: { _ in nil },
            setInt: { _, _ in },
            setFloat: { _, _ in },
            setDouble: { _, _ in },
            setBool: { _, _ in },
            setURL: { _, _ in },
            dictionaryRepresentation: { [:] }
        )
    }
    
    public static var mockDefault: Self {
        UserDefaultsClient(
            object: { _ in Date.now },
            set: { _, _ in },
            removeObject: { _ in },
            string: { _ in nil },
            array: { _ in nil },
            dictionary: { _ in nil },
            data: { _ in Data() },
            stringArray: { _ in [] },
            integer: { _ in 0 },
            float: { _ in 0 },
            double: { _ in 0 },
            bool: { _ in false },
            url: { _ in URL(string: "https://www.apple.com") },
            setInt: { _, _ in },
            setFloat: { _, _ in },
            setDouble: { _, _ in },
            setBool: { _, _ in },
            setURL: { _, _ in },
            dictionaryRepresentation: { [:] }
        )
    }
    
    /// Creates a mock UserDefaults client that reads from and writes to a shared storage dictionary.
    ///
    /// Use this for tests that need to verify caching behavior across multiple client instances.
    /// The storage is wrapped in a class so it can be captured by the client's closures.
    ///
    /// - Parameter initialStorage: Initial key-value pairs to populate the storage
    /// - Returns: A tuple containing the client and a reference to the storage for inspection
    ///
    /// Example:
    /// ```swift
    /// let (client, storage) = UserDefaultsClient.mockWithStorage(["key": "value"])
    /// client.set("newValue", "key")
    /// #expect(storage["key"] as? String == "newValue")
    /// ```
    public static func mockWithStorage(_ initialStorage: [String: Any] = [:]) -> (client: Self, storage: Storage) {
        let storage = Storage(initialStorage)

        let client = UserDefaultsClient(
            object: { key in storage[key] },
            set: { value, key in storage[key] = value },
            removeObject: { key in storage[key] = nil },
            string: { key in storage[key] as? String },
            array: { key in storage[key] as? [Any] },
            dictionary: { key in storage[key] as? [String: Any] },
            data: { key in storage[key] as? Data },
            stringArray: { key in storage[key] as? [String] },
            integer: { key in storage[key] as? Int ?? 0 },
            float: { key in storage[key] as? Float ?? 0 },
            double: { key in storage[key] as? Double ?? 0 },
            bool: { key in storage[key] as? Bool ?? false },
            url: { key in
                let value = storage[key]
                if let url = value as? URL {
                    return url
                } else if let urlString = value as? String {
                    return URL(string: urlString)
                }
                return nil
            },
            setInt: { value, key in storage[key] = value },
            setFloat: { value, key in storage[key] = value },
            setDouble: { value, key in storage[key] = value },
            setBool: { value, key in storage[key] = value },
            setURL: { url, key in storage[key] = url },
            dictionaryRepresentation: { storage.dict }
        )

        return (client, storage)
    }

    /// A reference-type wrapper around a dictionary for use with `mockWithStorage`.
    /// This allows the storage to be shared across multiple closures and inspected in tests.
    /// Every read and write takes a lock, so code under test may use it from any thread.
    ///
    /// The dictionary lives inside an `OSAllocatedUnfairLock`, so the compiler checks this
    /// type's `Sendable` conformance. Its values are `Any`, which isn't `Sendable`, so the lock
    /// is created with `init(uncheckedState:)` and read with `withLockUnchecked(_:)`.
    public final class Storage: Sendable {
        private let values: OSAllocatedUnfairLock<[String: Any]>

        public init(_ dict: [String: Any] = [:]) {
            self.values = OSAllocatedUnfairLock(uncheckedState: dict)
        }

        /// A snapshot of every stored value.
        ///
        /// Read-only on purpose. A settable computed property cannot express a compound mutation
        /// atomically: `dict[key] = value` compiles to get, mutate the copy, set, and the lock is
        /// released between the get and the set. A concurrent `removeValue` in that window is
        /// resurrected by the writeback. Keyed access goes through ``subscript(_:)`` and bulk
        /// clearing through ``removeAll()``, both of which hold the lock for the whole operation.
        public var dict: [String: Any] {
            values.withLockUnchecked { $0 }
        }

        public subscript(key: String) -> Any? {
            get { values.withLockUnchecked { $0[key] } }
            set { values.withLockUnchecked { $0[key] = newValue } }
        }

        /// Removes every stored value.
        public func removeAll() {
            values.withLockUnchecked { $0.removeAll() }
        }
    }
}
