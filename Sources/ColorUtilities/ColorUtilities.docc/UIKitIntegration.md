# UIKit Integration

Extensions for seamless integration with UIKit's UIColor and UIImage.

## Overview

ColorUtilities provides comprehensive UIKit integration, enabling easy conversion between color space types and UIColor, as well as utility methods for UIImage color manipulation.

## UIColor Conversions

### Creating UIColor from Color Spaces

```swift
import UIKit
import ColorUtilities

// From RGBA
let rgba = RGBA(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)
let uiColor1 = rgba.color()
let uiColor2 = UIColor(rgba: rgba)

// From HSBA
let hsba = HSBA(hue: 0.5, saturation: 0.8, brightness: 0.7, alpha: 1.0)
let uiColor3 = hsba.color
let uiColor4 = UIColor(hsba: hsba)

// From CMYKA
let cmyka = CMYKA(cyan: 0.5, magenta: 0.3, yellow: 0.1, black: 0.2, alpha: 1.0)
let uiColor5 = cmyka.color

// From Kelvin temperature
let kelvin = Kelvin(degrees: 6500)
let uiColor6 = kelvin.color
let uiColor7 = UIColor(kelvin: 2700, alpha: 1.0)
```

### Extracting Color Spaces from UIColor

```swift
let uiColor = UIColor(red: 0.8, green: 0.6, blue: 0.4, alpha: 1.0)

// Extract RGBA
let rgba = uiColor.rgba()
print("Red: \(rgba.red), Green: \(rgba.green), Blue: \(rgba.blue)")

// Extract HSBA
let hsba = uiColor.hsba()
print("Hue: \(hsba.hue), Saturation: \(hsba.saturation)")

// Extract CMYKA
let cmyka = uiColor.cmyka()

// Extract HSLA
let hsla = uiColor.hsla()

// Extract YUVA
let yuva = uiColor.yuva()
```

## Hex String Support

### Creating UIColor from Hex Strings

```swift
// With hash prefix
let red = UIColor(hexString: "#FF0000")

// Without hash prefix
let green = UIColor(hexString: "00FF00")

// Short form
let blue = UIColor(hexString: "#00F")

// With alpha
let transparent = UIColor(hexString: "#FF000080")
```

### Converting UIColor to Hex String

```swift
let uiColor = UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)
let hexString = uiColor.hexString

print(hexString)  // "FF8000"
```

## UIImage Utilities

### Tint Color with Fallback

Apply tint colors with a fallback option:

```swift
let image = UIImage(named: "icon")

// Use provided color, or fall back to default
let tintedImage1 = image?.withFallbackTintColor(
    customColor,
    fallbackColor: .systemBlue
)

// Use fallback when color is nil
let tintedImage2 = image?.withFallbackTintColor(
    nil,
    fallbackColor: .systemRed
)
```

## Round-Trip Conversions

UIColor conversions maintain color fidelity:

```swift
// RGBA round-trip
let originalRGBA = RGBA(red: 0.75, green: 0.5, blue: 0.25, alpha: 1.0)
let uiColor = originalRGBA.color()
let convertedRGBA = uiColor.rgba()

// Values match within floating-point precision
assert(abs(originalRGBA.red - convertedRGBA.red) < 0.01)

// HSBA round-trip
let originalHSBA = HSBA(hue: 0.6, saturation: 0.8, brightness: 0.7, alpha: 1.0)
let uiColor2 = originalHSBA.color
let convertedHSBA = uiColor2.hsba()

// Values match within floating-point precision
assert(abs(originalHSBA.hue - convertedHSBA.hue) < 0.01)
```

## Color Space Utilities

### Alpha Blending

Work with transparent colors:

```swift
let baseColor = UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
let rgba = baseColor.rgba()

// Create semi-transparent version
let transparent = RGBA(
    red: rgba.red,
    green: rgba.green,
    blue: rgba.blue,
    alpha: 0.5
)
let semiTransparentColor = transparent.color()
```

### Color Manipulation

Transform colors using color space properties:

```swift
let originalColor = UIColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 1.0)
let hsba = originalColor.hsba()

// Make brighter
let brighter = HSBA(
    hue: hsba.hue,
    saturation: hsba.saturation,
    brightness: min(hsba.brightness * 1.2, 1.0),
    alpha: hsba.alpha
)
let brighterColor = brighter.color

// Shift hue for complementary color
let complementary = HSBA(
    hue: (hsba.hue + 0.5).truncatingRemainder(dividingBy: 1.0),
    saturation: hsba.saturation,
    brightness: hsba.brightness,
    alpha: hsba.alpha
)
let complementaryColor = complementary.color
```

## Performance Considerations

- Color space conversions involve floating-point arithmetic
- For performance-critical code, cache converted UIColor instances
- UIColor natively uses RGBA or HSBA, so those conversions are most efficient
- CMYKA, YUVA, and Kelvin require intermediate conversion through RGBA

## Type Extensions

All UIKit integration is provided through extensions:

- `UIColor` extensions for creating from and converting to color spaces
- `UIImage` extensions for color manipulation utilities
- Each color space type provides `color` or `color()` properties/methods

## See Also

- <doc:RGBA> - RGB color space
- <doc:HSBA> - HSB color space
- <doc:Kelvin> - Color temperature
- [Apple Documentation: UIColor](https://developer.apple.com/documentation/uikit/uicolor)
