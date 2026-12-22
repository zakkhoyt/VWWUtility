import Foundation
import Testing
@testable import UserDefaultsClient

/// Compares the live client against `UserDefaults.standard`, one value type at a time.
///
/// Serialized because every test writes to the shared standard defaults.
@Suite(.serialized)
struct UserDefaultsClientTests {
    // swiftlint:disable user_defaults

    private let live: UserDefaultsClient = .live(domain: .standard)
    private let userDefaults = UserDefaults.standard
    
    private func verifyPurge(key: String) {
        // Ensure both do not contain the value yet
        userDefaults.removeObject(forKey: key)
        live.removeObject(key)
        #expect(userDefaults.object(forKey: key) == nil)
        #expect(live.object(key) == nil)
    }
    
    /// Tests reading, writing, purging `Any` value vs `UserDefaults`
    @Test func object() throws {
        let key = "AnyObjectTest"
        let stringValue = "Any String: \(Int.random(in: Int.min...Int.max))"
        
        // Cast to Any type, write, read back, case to string, compare
        let value: Any = stringValue
        
        verifyPurge(key: key)
                
        // Write to both
        userDefaults.set(value, forKey: key)
        live.set(value, key)

        // Read back, cast to String, compare
        #expect(try #require(userDefaults.object(forKey: key) as? String) == stringValue)
        #expect(try #require(live.object(key) as? String) == stringValue)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `String` value vs `UserDefaults`
    @Test func string() {
        let key = "StringTest"
        let value = "String: \(Int.random(in: Int.min...Int.max))"
        
        verifyPurge(key: key)
                
        // Write to both
        userDefaults.set(value, forKey: key)
        live.set(value, key)
        // Read back and compare
        #expect(userDefaults.string(forKey: key) == value)
        #expect(live.string(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `[]` value vs `UserDefaults`
    @Test func array() {
        let key = "ArrayTest"
        let value = (0..<10).map { _ in Int.random(in: Int.min...Int.max) }
        
        verifyPurge(key: key)
                
        // Write to both
        userDefaults.set(value, forKey: key)
        live.set(value, key)
        // Read back and compare
        #expect(userDefaults.array(forKey: key) as? [Int] == value)
        #expect(live.array(key) as? [Int] == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `[:]` value vs `UserDefaults`
    @Test func dictionary() {
        let key = "DictTest"
        let value = Dictionary(uniqueKeysWithValues: (0..<10).map { ("\($0)", Int.random(in: Int.min...Int.max)) })
        
        verifyPurge(key: key)
                
        // Write to both
        userDefaults.set(value, forKey: key)
        live.set(value, key)
        // Read back and compare
        #expect(userDefaults.dictionary(forKey: key) as? [String: Int] == value)
        #expect(live.dictionary(key) as? [String: Int] == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `Data` value vs `UserDefaults`
    @Test func data() {
        let key = "DataTest"
        let value = Data("SomeStringAsData".utf8)
        
        verifyPurge(key: key)
        
        // Write to both
        userDefaults.set(value, forKey: key)
        live.set(value, key)
        #expect(userDefaults.data(forKey: key) == value)
        #expect(live.data(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `[String]` value vs `UserDefaults`
    @Test func stringArray() {
        let key = "StringArrayTest"
        let value = (0..<10).map { _ in "\(Int.random(in: Int.min...Int.max))" }
        
        verifyPurge(key: key)
                
        // Write to both
        userDefaults.set(value, forKey: key)
        live.set(value, key)
        // Read back and compare
        #expect(userDefaults.stringArray(forKey: key) == value)
        #expect(live.stringArray(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `Int` value vs `UserDefaults`
    @Test func int() {
        let key = "IntTest"
        let value = Int.random(in: Int.min...Int.max)
        
        verifyPurge(key: key)
        
        // Write to both
        userDefaults.set(value, forKey: key)
        live.setInt(value, key)
        #expect(userDefaults.integer(forKey: key) == value)
        #expect(live.integer(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `Float` value vs `UserDefaults`
    @Test func float() {
        let key = "FloatTest"
        let value = Float.random(in: Float(Int.min)...Float(Int.max)) / Float.pi
        
        verifyPurge(key: key)
        
        // Write to both
        userDefaults.set(value, forKey: key)
        live.setFloat(value, key)
        #expect(userDefaults.float(forKey: key) == value)
        #expect(live.float(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `Double` value vs `UserDefaults`
    @Test func double() {
        let key = "DoubleTest"
        let value = Double.random(in: Double(Int.min)...Double(Int.max)) / Double.pi
        
        verifyPurge(key: key)
        
        // Write to both
        userDefaults.set(value, forKey: key)
        live.setDouble(value, key)
        #expect(userDefaults.double(forKey: key) == value)
        #expect(live.double(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `Bool` value vs `UserDefaults`
    @Test func bool() {
        let key = "BoolTest"
        let value = Bool.random()
        
        verifyPurge(key: key)
        
        // Write to both
        userDefaults.set(value, forKey: key)
        live.setBool(value, key)
        #expect(userDefaults.bool(forKey: key) == value)
        #expect(live.bool(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `URL` value vs `UserDefaults`
    @Test func url() throws {
        let key = "URLTest"
        let value = try #require(URL(string: "https://example.com"))
        
        verifyPurge(key: key)
        
        // Write to both
        userDefaults.set(value, forKey: key)
        live.setURL(value, key)
        #expect(userDefaults.url(forKey: key) == value)
        #expect(live.url(key) == value)
        
        verifyPurge(key: key)
    }
    
    /// Tests reading, writing, purging `Codable` value
    @Test func codableObjectSupport() throws {
        let key = "CodableObjectTest"
        let value = MyCodableStruct()
        
        verifyPurge(key: key)

        try live.setCodable(value, forKey: key)
        
        let decodedObject: MyCodableStruct? = try live.codable(forKey: key)
        
        #expect(try #require(decodedObject) == value)
        
        verifyPurge(key: key)
    }

    /// The failing client records an issue as soon as one of its closures is called.
    @Test func failingClientRecordsAnIssueWhenUsed() {
        withKnownIssue {
            _ = UserDefaultsClient.failing().string("key")
        }
    }

    // swiftlint:enable user_defaults
}

private struct MyCodableStruct: Codable, Equatable {
    let name: String
    let date: Date
    let intValue: Int
    let doubleValue: Double
    let uuid: UUID
    
    init() {
        self.date = Date()
        self.name = "\(date.timeIntervalSince1970)"
        self.intValue = Int(date.timeIntervalSince1970)
        self.doubleValue = date.timeIntervalSince1970
        self.uuid = UUID()
    }
}
