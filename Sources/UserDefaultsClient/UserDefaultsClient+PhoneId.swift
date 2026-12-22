//
//  UserDefaultsClient+PhoneId.swift
//

import Foundation

extension UserDefaultsClient {
    /// The key used to store the phone identifier in UserDefaults.
    private static let phoneIdKey = "PhoneId"
    
    /// Returns the phone identifier, creating and storing a new one if it doesn't exist.
    ///
    /// This generates a unique identifier for the device/app installation that persists
    /// across app launches. The identifier is stored as a UUID string in UserDefaults.
    /// A stored value that isn't a valid UUID string is replaced with a new identifier.
    ///
    /// - Returns: Returns: A UUID representing the phone identifier
    public func phoneIdentifier() -> UUID {
        if let existingId = string(Self.phoneIdKey),
           let uuid = UUID(uuidString: existingId) {
            return uuid
        } else {
            let uuid = UUID()
            set(uuid.uuidString, Self.phoneIdKey)
            return uuid
        }
    }
}
