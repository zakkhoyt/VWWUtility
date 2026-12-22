// Ported from a test-support module. It lives in the test target here, records Swift Testing
// issues instead of calling `XCTFail`, and drops the `Applyable` conformance that module added.
import Testing
@testable import UserDefaultsClient

extension UserDefaultsClient {
    /// A client that records a test issue whenever any of its closures is called.
    static func failing(
        sourceLocation: SourceLocation = #_sourceLocation
    ) -> Self {
        UserDefaultsClient(
            object: { _ in
                Issue.record("`object` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            set: { _, _ in
                Issue.record("`set` shouldn't have been used", sourceLocation: sourceLocation)
            },
            removeObject: { _ in
                Issue.record("`removeObject` shouldn't have been used", sourceLocation: sourceLocation)
            },
            string: { _ in
                Issue.record("`string` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            array: { _ in
                Issue.record("`array` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            dictionary: { _ in
                Issue.record("`dictionary` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            data: { _ in
                Issue.record("`data` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            stringArray: { _ in
                Issue.record("`stringArray` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            integer: { _ in
                Issue.record("`integer` shouldn't have been used", sourceLocation: sourceLocation)
                return 0
            },
            float: { _ in
                Issue.record("`float` shouldn't have been used", sourceLocation: sourceLocation)
                return 0
            },
            double: { _ in
                Issue.record("`double` shouldn't have been used", sourceLocation: sourceLocation)
                return 0
            },
            bool: { _ in
                Issue.record("`bool` shouldn't have been used", sourceLocation: sourceLocation)
                return false
            },
            url: { _ in
                Issue.record("`url` shouldn't have been used", sourceLocation: sourceLocation)
                return nil
            },
            setInt: { _, _ in
                Issue.record("`setInt` shouldn't have been used", sourceLocation: sourceLocation)
            },
            setFloat: { _, _ in
                Issue.record("`setFloat` shouldn't have been used", sourceLocation: sourceLocation)
            },
            setDouble: { _, _ in
                Issue.record("`setDouble` shouldn't have been used", sourceLocation: sourceLocation)
            },
            setBool: { _, _ in
                Issue.record("`setBool` shouldn't have been used", sourceLocation: sourceLocation)
            },
            setURL: { _, _ in
                Issue.record("`setURL` shouldn't have been used", sourceLocation: sourceLocation)
            },
            dictionaryRepresentation: {
                Issue.record("`dictionaryRepresentation` shouldn't have been used", sourceLocation: sourceLocation)
                return [:]
            }
        )
    }
}
