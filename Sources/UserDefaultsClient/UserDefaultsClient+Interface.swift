import Foundation

/// A client wrapper interface to get and set user defaults
///
/// - Important: Every closure is `@Sendable`, so the compiler checks that an implementation only captures
/// thread-safe state. `UserDefaults` itself is not `Sendable` in the SDK (although Apple documents it as
/// thread-safe), so ``live(domain:)`` captures the domain's suite name and resolves `UserDefaults` in each call.
public struct UserDefaultsClient: Sendable {
    public enum Domain {
        case standard
#if USER_DEFAULTS_APP_GROUPS_ENABLED
        case appGroup
#endif
        case suite(name: String)
    }
    
    // MARK: - These closures mimic the UserDefaults API (signature and declaration order)

    /// Will search the receiver's search list for a default with the key 'key' and return it.
    /// If another process has changed defaults in the search list, `UserDefaults` will automatically update to the latest values.
    /// If the `key` in question has been marked as ubiquitous via a Defaults Configuration File,
    /// the latest value may not be immediately available, and the registered value will be returned instead.
    /// - Parameter key: The key to search under
    /// - Returns: The value stored under `key`, if found.
    public var object: @Sendable (_ key: String) -> Any?

    /// Immediately stores a value (or removes the value if nil is passed as the value) for the provided key, then asynchronously stores the value persistently, where it is made available to other processes.
    /// - Parameters:
    ///   - value: The value to store
    ///   - key: The key to store it under
    public var set: @Sendable (_ value: Any?, _ key: String) -> Void
    
    /// Equivalent to `setObject(nil,: key)`
    /// - Parameter key: The key to delete value for.
    public var removeObject: @Sendable (_ key: String) -> Void
    
    /// Equivalent to `object(forKey:)`, except that it will convert `Numeric` values to their `String` representation.
    /// If a non-string non-number value is found, nil will be returned.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `String` if found, otherwise `nil`.
    public var string: @Sendable (_ key: String) -> String?

    /// Equivalent to `object(forKey:)`, except that it will return nil if the value is not an Array.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `[Any]` if found, otherwise `nil`.
    public var array: @Sendable (_ key: String) -> [Any]?
    
    /// Equivalent to `object(forKey:)`, except that it will return nil if the value is not an `[String: Any]`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `[String: Any]` if found, otherwise `nil`.
    public var dictionary: @Sendable (_ key: String) -> [String: Any]?

    /// Equivalent to `object(forKey:)`, except that it will return nil if the value is not `Data`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `Data` if found, otherwise `nil`.
    public var data: @Sendable (_ key: String) -> Data?
    
    /// Equivalent to `object(forKey:)`, except that it will return nil if the value is not `[String]`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `[String]` if found, otherwise `nil`.
    public var stringArray: @Sendable (_ key: String) -> [String]?
    
    /// Equivalent to `object(forKey:)`, except that it converts the returned value to an `Int`.
    /// If the value is anything other than `Int`, it will be converted to `Int` with a fallback of `0`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `Int` if found, otherwise `0`.
    public var integer: @Sendable (_ key: String) -> Int

    /// Equivalent to `object(forKey:)`, except that it converts the returned value to an `Float`.
    /// If the value is anything other than `Float`, it will be converted to `Float` with a fallback of `0`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `Float` if found, otherwise `0`.
    public var float: @Sendable (_ key: String) -> Float
    
    /// Equivalent to `object(forKey:)`, except that it converts the returned value to an `Double`.
    /// If the value is anything other than `Double`, it will be converted to `Double` with a fallback of `0`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `Double` if found, otherwise `nil`.
    public var double: @Sendable (_ key: String) -> Double
    
    /// Equivalent to `object(forKey:)`, except that it converts the returned value to an `Bool`.
    /// If the value is anything other than `Bool`, it will be converted to `Bool` with a fallback of `false`.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `Bool` if found, otherwise `false`.
    public var bool: @Sendable (_ key: String) -> Bool

    /// Equivalent to `object(forKey:)`, except that it converts the returned value to a `URL`.
    /// If the value is a `String` path, then it will construct a file `URL` to that path.
    /// If the value is an archived `URL` from `set(url:forKey:)` it will be unarchived.
    /// If the value is absent or can't be converted to a `URL`, `nil` will be returned.
    /// - Parameter key: The key to read the value from.
    /// - Returns: `URL` if found, otherwise `nil`.
    public var url: @Sendable (_ key: String) -> URL?
    
    /// Convenience wrapper around `set(:forKey:)` where `value` is an `Int`.
    /// - Parameters:
    ///   - value: The value to store
    ///   - key: The key to write the value to.
    public var setInt: @Sendable (_ value: Int, _ key: String) -> Void

    /// Convenience wrapper around `set(:forKey:)` where `value` is an `Float`.
    /// - Parameters:
    ///   - value: The value to store
    ///   - key: The key to write the value to.
    public var setFloat: @Sendable (_ value: Float, _ key: String) -> Void

    /// Convenience wrapper around `set(:forKey:)` where `value` is an `Double`.
    /// - Parameters:
    ///   - value: The value to store
    ///   - key: The key to write the value to.
    public var setDouble: @Sendable (_ value: Double, _ key: String) -> Void

    /// Convenience wrapper around `set(:forKey:)` where `value` is a `Bool`.
    /// - Parameters:
    ///   - value: The value to store
    ///   - key: The key to write the value to.
    public var setBool: @Sendable (_ value: Bool, _ key: String) -> Void

    /// Convenience wrapper around `set(:forKey:)` except that the `value` is archived to a `Data`.
    /// Use `url(forKey:)` to retrieve values set this way.
    /// - Parameters:
    ///   - value: The value to store
    ///   - key: The key to write the value to.
    public var setURL: @Sendable (_ url: URL?, _ key: String) -> Void
        
    /// Returns a composite snapshot of the values in the receiver's search list, such that
    /// `receiver.dictionaryRepresentation().object(forKey:x)`
    /// will return the same thing as
    /// `receiver.object(forKey:x)`.
    /// - Returns: A composite snapshot of the values in the receiver's search list, such that [[receiver dictionaryRepresentation] objectForKey:x] will return the same thing as [receiver objectForKey:x].
    public var dictionaryRepresentation: @Sendable () -> [String: Any]
    
    public init(
        object: @escaping @Sendable (String) -> Any?,
        set: @escaping @Sendable (Any?, String) -> Void,
        removeObject: @escaping @Sendable (String) -> Void,
        string: @escaping @Sendable (String) -> String?,
        array: @escaping @Sendable (String) -> [Any]?,
        dictionary: @escaping @Sendable (String) -> [String: Any]?,
        data: @escaping @Sendable (String) -> Data?,
        stringArray: @escaping @Sendable (String) -> [String]?,
        integer: @escaping @Sendable (String) -> Int,
        float: @escaping @Sendable (String) -> Float,
        double: @escaping @Sendable (String) -> Double,
        bool: @escaping @Sendable (String) -> Bool,
        url: @escaping @Sendable (String) -> URL?,
        setInt: @escaping @Sendable (Int, String) -> Void,
        setFloat: @escaping @Sendable (Float, String) -> Void,
        setDouble: @escaping @Sendable (Double, String) -> Void,
        setBool: @escaping @Sendable (Bool, String) -> Void,
        setURL: @escaping @Sendable (URL?, String) -> Void,
        dictionaryRepresentation: @escaping @Sendable () -> [String: Any]
    ) {
        self.object = object
        self.set = set
        self.removeObject = removeObject
        self.string = string
        self.array = array
        self.dictionary = dictionary
        self.data = data
        self.stringArray = stringArray
        self.integer = integer
        self.float = float
        self.double = double
        self.bool = bool
        self.url = url
        self.setInt = setInt
        self.setFloat = setFloat
        self.setDouble = setDouble
        self.setBool = setBool
        self.setURL = setURL
        self.dictionaryRepresentation = dictionaryRepresentation
    }
}

extension UserDefaultsClient.Domain: CustomStringConvertible {
    public var description: String {
        switch self {
        case .standard: "standard"
#if USER_DEFAULTS_APP_GROUPS_ENABLED
        case .appGroup: "appGroup"
#endif
        case .suite(let name): "suite(name: \(name)"
        }
    }
}
