import Foundation

/// A typed key for a value persisted in `UserDefaults` as JSON.
///
/// Declare keys once as statics so the name and default live together:
/// ```swift
/// extension UserDefaultsKey where Value == AppSettings {
///     static let appSettings = UserDefaultsKey(name: "appSettings", defaultValue: AppSettings())
/// }
/// ```
///
/// ## Schema evolution
/// Values are stored as JSON. When a settings struct gains a field, JSON written by an older
/// app version lacks it, and the synthesized `Decodable` conformance throws `keyNotFound`. The
/// client would then fall back to ``defaultValue`` and every saved setting would be lost.
/// Avoid that by writing a tolerant `init(from:)` that uses `decodeIfPresent(_:forKey:) ?? default`
/// for each field:
/// ```swift
/// struct AppSettings: Codable, Sendable, Equatable {
///     var volume: Double = 0.5
///     var showMeters: Bool = true   // added in a later version
///
///     init() {}
///
///     init(from decoder: any Decoder) throws {
///         let container = try decoder.container(keyedBy: CodingKeys.self)
///         volume = try container.decodeIfPresent(Double.self, forKey: .volume) ?? volume
///         showMeters = try container.decodeIfPresent(Bool.self, forKey: .showMeters) ?? showMeters
///     }
/// }
/// ```
/// Unknown keys in old or newer data are ignored by default. Renaming or retyping a field needs
/// a manual migration (decode the old key, then assign).
public struct UserDefaultsKey<Value: Codable & Sendable>: Sendable {
    /// The `UserDefaults` key the JSON data is stored under.
    public let name: String

    /// The value used when nothing is stored or the stored data cannot be decoded.
    public let defaultValue: Value

    /// Creates a key.
    /// - Parameters:
    ///   - name: The `UserDefaults` key.
    ///   - defaultValue: The value to use when nothing valid is stored.
    public init(name: String, defaultValue: Value) {
        self.name = name
        self.defaultValue = defaultValue
    }
}
