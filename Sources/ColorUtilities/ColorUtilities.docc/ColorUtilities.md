# ``ColorUtilities``

A comprehensive Swift package for working with multiple color space representations and conversions.

## Overview

ColorUtilities provides a suite of color space types and utilities for iOS/macOS applications. The package enables seamless conversion between different color representations, making it ideal for:

- Device control with specific color requirements (IoT, lighting systems)
- Image processing and color manipulation
- UI/UX work requiring precise color transformations
- Color temperature calculations for lighting applications

### Supported Color Spaces

The package includes the following color space implementations:

- **<doc:RGBA>** - Red, Green, Blue, Alpha color space
- **<doc:HSBA>** - Hue, Saturation, Brightness, Alpha color space
- **<doc:HSLA>** - Hue, Saturation, Lightness, Alpha color space
- **<doc:CMYKA>** - Cyan, Magenta, Yellow, Black (Key), Alpha color space
- **<doc:YUVA>** - Luma, Blue-difference, Red-difference, Alpha color space
- **<doc:Kelvin>** - Color temperature in Kelvin degrees
- **<doc:KKelvin>** - Enhanced Kelvin implementation with detailed documentation

### Quick Start

```swift
import ColorUtilities

// Create an RGBA color
let red = RGBA(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)

// Convert to HSB
let hsb = red.hsba
print("Hue: \(hsb.hue), Saturation: \(hsb.saturation), Brightness: \(hsb.brightness)")

// Convert to Kelvin temperature
let kelvin = Kelvin(degrees: 6500) // Daylight
let daylightColor = kelvin.rgba

// Use with UIKit
#if os(iOS)
import UIKit
let uiColor = red.color()
#endif
```

### Color Space Conversions

``RGBA``, ``HSBA``, ``HSLA``, ``CMYKA`` and ``YUVA`` convert to and from each other. ``Kelvin`` and ``KKelvin`` convert to ``RGBA`` only:

```swift
let rgba = RGBA(red: 0.75, green: 0.5, blue: 0.25)

// Convert to different spaces
let hsba = rgba.hsba
let hsla = rgba.hsla
let cmyka = rgba.cmyka
let yuva = rgba.yuva

// Convert back to RGBA
let backToRGBA = hsba.rgba
```

### UIKit and SwiftUI Integration

The package includes extensions for seamless integration with Apple's UI frameworks:

```swift
#if os(iOS)
import UIKit

// UIColor conversions
let uiColor = UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)
let rgba = uiColor.rgba()
let hsba = uiColor.hsba()

// Hex string support
let fromHex = UIColor(hexString: "#FF8000")
let hexString = uiColor.hexString
#endif
```

### Kelvin Temperature Scale

Work with color temperatures for lighting applications:

```swift
// Use predefined constants
let candle = Kelvin(degrees: Kelvin.candle)      // 1900K
let tungsten = Kelvin(degrees: Kelvin.tungsten)  // 2700K
let daylight = Kelvin(degrees: Kelvin.daylight)  // 6500K

// Convert to RGB
let warmColor = candle.rgba
let coolColor = daylight.rgba
```

## Topics

### Color Space Types

- ``RGBA``
- ``HSBA``
- ``HSLA``
- ``CMYKA``
- ``YUVA``
- ``Kelvin``
- ``KKelvin``

### Utility Types

- ``ColorString``
- ``ColorStringType``

### UIKit Extensions

- <doc:UIKitIntegration>

### SwiftUI Extensions

- <doc:SwiftUIIntegration>
