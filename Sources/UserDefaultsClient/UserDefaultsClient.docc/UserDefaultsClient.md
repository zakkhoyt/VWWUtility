# ``UserDefaultsClient``

Provides a version of `UserDefaults` wrapped in a `Client` interface.

## Overview

``UserDefaultsClient`` is a struct of `@Sendable` closures that mirror the `UserDefaults` API, in
the same order and with the same signatures. Code that reads and writes defaults takes a client
instead of touching `UserDefaults` directly, so tests and previews can swap in another one.

- ``UserDefaultsClient/live(domain:)`` reads and writes the standard defaults or a named suite.
- ``UserDefaultsClient/noOp``, ``UserDefaultsClient/mock`` and ``UserDefaultsClient/mockDefault``
  return fixed values and store nothing.
- ``UserDefaultsClient/mockWithStorage(_:)`` and ``UserDefaultsClient/inMemory()`` keep values in a
  locked dictionary.

Typed, persisted settings build on top of the client:

- ``UserDefaultsKey`` pairs a key name with a default value. ``UserDefaultsClient/value(for:)``,
  ``UserDefaultsClient/set(_:for:)`` and ``UserDefaultsClient/removeValue(for:)`` store it as JSON.
- ``UserDefault`` is a property wrapper over one key.
- ``PersistedValue`` is an `@Observable` value that SwiftUI can bind to. It saves on every change.
- ``UserDefaultsClient/autosave(_:observing:)`` saves a value that another model owns whenever it
  changes.

```swift
extension UserDefaultsKey where Value == AppSettings {
    static let appSettings = UserDefaultsKey(name: "appSettings", defaultValue: AppSettings())
}

let client = UserDefaultsClient.live(domain: .standard)
var settings = client.value(for: .appSettings)
settings.volume = 0.8
client.set(settings, for: .appSettings)
```

## Topics

### Clients

- ``UserDefaultsClient/live(domain:)``
- ``UserDefaultsClient/inMemory()``
- ``UserDefaultsClient/mockWithStorage(_:)``
- ``UserDefaultsClient/Storage``

### Typed Keys

- ``UserDefaultsKey``
- ``UserDefaultsClient/value(for:)``
- ``UserDefaultsClient/set(_:for:)``
- ``UserDefaultsClient/removeValue(for:)``

### Persisted Settings

- ``UserDefault``
- ``PersistedValue``
- ``UserDefaultsClient/autosave(_:observing:)``
