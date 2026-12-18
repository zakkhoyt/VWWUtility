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

@MainActor
@Observable
private final class SettingsModel {
    var settings = Settings()
}

@MainActor
@Suite struct AutosaveTests {
    /// Waits up to two seconds for `condition`, because `autosave` saves asynchronously.
    private func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0..<200 where !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    @Test func savesTheFirstValueAndEachChange() async throws {
        let client = UserDefaultsClient.inMemory()
        let model = SettingsModel()
        model.settings.volume = 0.3
        let task = client.autosave(settingsKey) { model.settings }
        defer { task.cancel() }

        try await waitUntil { client.data(settingsKey.name) != nil }
        #expect(client.value(for: settingsKey) == Settings(volume: 0.3, showMeters: true))

        model.settings.volume = 0.7
        try await waitUntil { client.value(for: settingsKey).volume == 0.7 }
        #expect(client.value(for: settingsKey) == Settings(volume: 0.7, showMeters: true))

        model.settings.showMeters = false
        try await waitUntil { !client.value(for: settingsKey).showMeters }
        #expect(client.value(for: settingsKey) == Settings(volume: 0.7, showMeters: false))
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    @Test func stopsSavingWhenCancelled() async throws {
        let client = UserDefaultsClient.inMemory()
        let model = SettingsModel()
        let task = client.autosave(settingsKey) { model.settings }
        try await waitUntil { client.data(settingsKey.name) != nil }

        task.cancel()
        try await Task.sleep(for: .milliseconds(50))
        model.settings.volume = 0.9
        try await Task.sleep(for: .milliseconds(200))
        #expect(client.value(for: settingsKey) == Settings())
    }
}
