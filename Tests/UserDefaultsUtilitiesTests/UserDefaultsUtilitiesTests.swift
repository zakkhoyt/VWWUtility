import Foundation
import Testing
@testable import UserDefaultsUtilities

private struct Settings: Codable, Sendable, Equatable {
    var volume: Double = 0.5
    var showMeters: Bool = true

    init() {}

    init(volume: Double, showMeters: Bool) {
        self.volume = volume
        self.showMeters = showMeters
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        volume = try container.decodeIfPresent(Double.self, forKey: .volume) ?? volume
        showMeters = try container.decodeIfPresent(Bool.self, forKey: .showMeters) ?? showMeters
    }
}

private let settingsKey = UserDefaultsKey(name: "settings", defaultValue: Settings())

@Suite struct UserDefaultsClientTests {
    @Test func roundTrip() {
        let client = UserDefaultsClient.inMemory()
        client.set(Settings(volume: 0.9, showMeters: false), for: settingsKey)
        #expect(client.value(for: settingsKey) == Settings(volume: 0.9, showMeters: false))
    }

    @Test func defaultWhenMissing() {
        #expect(UserDefaultsClient.inMemory().value(for: settingsKey) == Settings())
    }

    @Test func defaultWhenCorrupt() {
        let client = UserDefaultsClient.inMemory()
        client.setData(Data("not json".utf8), settingsKey.name)
        #expect(client.value(for: settingsKey) == Settings())
    }

    @Test func oldDataMissingFieldKeepsOtherValues() {
        let client = UserDefaultsClient.inMemory()
        client.setData(Data(#"{"volume":0.8}"#.utf8), settingsKey.name)
        #expect(client.value(for: settingsKey) == Settings(volume: 0.8, showMeters: true))
    }

    @Test func removeValueRestoresDefault() {
        let client = UserDefaultsClient.inMemory()
        client.set(Settings(volume: 0.1, showMeters: false), for: settingsKey)
        client.removeValue(for: settingsKey)
        #expect(client.value(for: settingsKey) == Settings())
    }

    @Test func liveUsesUserDefaultsSuite() {
        let suite = "UserDefaultsUtilitiesTests.\(UUID().uuidString)"
        defer { UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite) }
        let client = UserDefaultsClient.live(suiteName: suite)
        client.set(Settings(volume: 0.2, showMeters: false), for: settingsKey)
        #expect(client.value(for: settingsKey) == Settings(volume: 0.2, showMeters: false))
    }
}

@MainActor
@Suite struct PersistedValueTests {
    @Test func writesOnChangeAndReloads() {
        let client = UserDefaultsClient.inMemory()
        let first = PersistedValue(key: settingsKey, client: client)
        #expect(first.value == Settings())
        first.value.volume = 0.75
        #expect(client.value(for: settingsKey).volume == 0.75)

        let second = PersistedValue(key: settingsKey, client: client)
        #expect(second.value.volume == 0.75)
    }

    @Test func resetRestoresDefault() {
        let client = UserDefaultsClient.inMemory()
        let persisted = PersistedValue(key: settingsKey, client: client)
        persisted.value = Settings(volume: 0.1, showMeters: false)
        persisted.reset()
        #expect(persisted.value == Settings())
        #expect(client.value(for: settingsKey) == Settings())
    }

    @Test func propertyWrapperReadsAndWrites() {
        struct Prefs {
            @UserDefault var settings: Settings
        }
        let client = UserDefaultsClient.inMemory()
        let prefs = Prefs(settings: UserDefault(settingsKey, client: client))
        #expect(prefs.settings == Settings())
        prefs.settings.volume = 0.3
        #expect(prefs.settings.volume == 0.3)
        #expect(client.value(for: settingsKey).volume == 0.3)
    }
}
