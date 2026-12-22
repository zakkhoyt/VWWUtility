import Foundation
import Testing
@testable import UserDefaultsClient

@Suite struct MockWithStorageTests {
    @Test func readsAndWritesSharedStorage() {
        let (client, storage) = UserDefaultsClient.mockWithStorage(["seeded": "value"])
        #expect(client.string("seeded") == "value")

        client.set("newValue", "key")
        #expect(storage["key"] as? String == "newValue")

        client.setInt(7, "count")
        #expect(client.integer("count") == 7)

        client.removeObject("key")
        #expect(client.object("key") == nil)

        storage.removeAll()
        #expect(client.dictionaryRepresentation().isEmpty)
    }

    @Test func urlReadsURLsAndStrings() {
        let (client, storage) = UserDefaultsClient.mockWithStorage()
        storage["asString"] = "https://example.com/a"
        client.setURL(URL(string: "https://example.com/b"), "asURL")
        #expect(client.url("asString") == URL(string: "https://example.com/a"))
        #expect(client.url("asURL") == URL(string: "https://example.com/b"))
        #expect(client.url("missing") == nil)
    }

    /// Writes from many tasks at once. Every write must land, which needs the storage lock.
    @Test func concurrentWritesAllLand() async {
        let (client, storage) = UserDefaultsClient.mockWithStorage()
        let count = 1000
        await withTaskGroup(of: Void.self) { group in
            for index in 0..<count {
                group.addTask { client.setInt(index, "key\(index)") }
            }
        }
        #expect(storage.dict.count == count)
        #expect(client.integer("key\(count - 1)") == count - 1)
    }

    @Test func inMemoryStartsEmptyEachTime() {
        let first = UserDefaultsClient.inMemory()
        first.set("value", "key")
        #expect(first.string("key") == "value")
        #expect(UserDefaultsClient.inMemory().string("key") == nil)
    }
}

@Suite struct PhoneIdentifierTests {
    @Test func createsThenReusesTheIdentifier() {
        let (client, storage) = UserDefaultsClient.mockWithStorage()
        let first = client.phoneIdentifier()
        #expect(storage["PhoneId"] as? String == first.uuidString)
        #expect(client.phoneIdentifier() == first)
    }

    /// The ported version force-unwrapped `UUID(uuidString:)`, which crashed on a bad stored value.
    @Test func replacesAnInvalidStoredValue() {
        let (client, storage) = UserDefaultsClient.mockWithStorage(["PhoneId": "not a uuid"])
        let identifier = client.phoneIdentifier()
        #expect(storage["PhoneId"] as? String == identifier.uuidString)
        #expect(client.phoneIdentifier() == identifier)
    }
}

@Suite struct LiveDomainTests {
    @Test func suiteDomainIsSeparateFromStandard() throws {
        let suite = "UserDefaultsClientTests.\(UUID().uuidString)"
        defer { UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite) }
        let client = UserDefaultsClient.live(domain: .suite(name: suite))
        let key = "LiveDomainTests.\(UUID().uuidString)"

        client.set("suite value", key)
        #expect(client.string(key) == "suite value")
        #expect(try #require(UserDefaults(suiteName: suite)).string(forKey: key) == "suite value")
        #expect(UserDefaultsClient.live(domain: .standard).string(key) == nil)
    }
}
