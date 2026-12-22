import Foundation

extension UserDefaultsClient {
    /// A client that keeps every value in memory, for tests and SwiftUI previews.
    ///
    /// Each call returns a new, empty store. It is ``mockWithStorage(_:)`` without the storage
    /// handle; use that instead when a test needs to inspect or seed the stored values.
    public static func inMemory() -> Self {
        mockWithStorage().client
    }
}
