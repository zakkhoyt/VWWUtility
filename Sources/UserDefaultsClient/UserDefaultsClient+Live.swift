import Foundation

extension UserDefaultsClient {
    public static func live(
        domain: Domain
    ) -> Self {
        // swiftlint:disable user_defaults

        // Fetch the suite name for domain (`nil` means `UserDefaults.standard`).
        //
        // `UserDefaults` is not `Sendable` in the SDK, so the `@Sendable` closures below can't
        // capture an instance. They capture the suite name and resolve `UserDefaults` in each
        // call instead. Every instance for one suite name reads and writes the same store.
        let suiteName: String?

        switch domain {
        case .standard:
            suiteName = nil
#if USER_DEFAULTS_APP_GROUPS_ENABLED
        case .appGroup(let appGroupName):
            guard UserDefaults(suiteName: appGroupName) != nil else {
                assertionFailure("Failed to create UserDefaults with suiteName: \(appGroupName)")
                suiteName = nil
                break
            }
            suiteName = appGroupName
#endif
        case .suite(let name):
            guard UserDefaults(suiteName: name) != nil else {
                assertionFailure("Failed to create UserDefaults with suiteName: \(name)")
                suiteName = nil
                break
            }
            suiteName = name
        }

        @Sendable func userDefaults() -> UserDefaults {
            suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
        }

        return UserDefaultsClient(
            object: { userDefaults().object(forKey: $0) },
            set: { userDefaults().set($0, forKey: $1) },
            removeObject: { userDefaults().removeObject(forKey: $0) },
            string: { userDefaults().string(forKey: $0) },
            array: { userDefaults().array(forKey: $0) },
            dictionary: { userDefaults().dictionary(forKey: $0) },
            data: { userDefaults().data(forKey: $0) },
            stringArray: { userDefaults().stringArray(forKey: $0) },
            integer: { userDefaults().integer(forKey: $0) },
            float: { userDefaults().float(forKey: $0) },
            double: { userDefaults().double(forKey: $0) },
            bool: { userDefaults().bool(forKey: $0) },
            url: { userDefaults().url(forKey: $0) },
            setInt: { userDefaults().set($0, forKey: $1) },
            setFloat: { userDefaults().set($0, forKey: $1) },
            setDouble: { userDefaults().set($0, forKey: $1) },
            setBool: { userDefaults().set($0, forKey: $1) },
            setURL: { userDefaults().set($0, forKey: $1) },
            dictionaryRepresentation: { userDefaults().dictionaryRepresentation() }
        )
    }
    
    // swiftlint:enable user_defaults
}
