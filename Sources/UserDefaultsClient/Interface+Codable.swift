//
//  Interface+Codable.swift
//  VWWUtility
//
//  Created by Zakk Hoyt on 2024-10-03.
//

import Foundation

// Adds Codable read write support via wrappers.
// Why? Since the getter function requires a generic type
// this would be a real pain to have in the init. This would
// mean that you'd have to worry about Swift being able to infer
// T even when you aren't using it for Coable.
//
// These functions wrap the public interface so it's not doing
// anythign crazy and can still suppport live, mock, failing, etc...
extension UserDefaultsClient {
    /// Retrieves any `Decodable` type by first converting obtaining
    /// `Data` from storgage under `key`, then using `decoder` to
    /// decode as `T.self`.
    /// then reading
    /// - Parameters:
    ///   - key: Where to look in `UserDefaults`
    ///   - decoder: A `JSONDecoder` instance
    /// - Throws: Can throw `DecodingError`
    /// - SeeAlso: `JSONDecoder.decode(:from:)`
    /// - Returns: An instance of `T` if one can be read and decoded.
    /// Otherwise `nil`
    public func codable<T: Decodable>(
        forKey key: String,
        usingDecoder decoder: JSONDecoder = JSONDecoder()
    ) throws -> T? {
        guard let data = data(key) else {
            return nil
        }
        return try decoder.decode(T.self, from: data)
    }
    
    /// Persists any `Encodable` type by first converting to `Data`, then
    /// writing into `UserDefaults`
    /// - Parameters:
    ///   - object: The `Encodable` instance to persist
    ///   - key: A `String` key to store the encoded `Data` under.
    ///   - encoder: A `JSONEncoder` used to convert `object` to `Data`
    /// - Throws: Can throw `EncodingError`.
    /// - SeeAlso: `Foundation/JSONEncoder.encode(value:)`
    public func setCodable(
        _ object: some Encodable,
        forKey key: String,
        usingEncoder encoder: JSONEncoder = JSONEncoder()
    ) throws {
        try set(encoder.encode(object), key)
    }
}
