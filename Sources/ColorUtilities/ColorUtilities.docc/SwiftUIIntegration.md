# SwiftUI Integration

Extensions for seamless integration with SwiftUI's Color type.

## Overview

ColorUtilities provides SwiftUI integration through Color extensions, enabling conversion between color space types and SwiftUI Color, plus utility methods for color generation and manipulation.

## Color Conversions

### Creating SwiftUI Color from Color Spaces

```swift
import SwiftUI
import ColorUtilities

// From RGBA
let rgba = RGBA(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)
let color = Color(red: rgba.red, green: rgba.green, blue: rgba.blue, opacity: rgba.alpha)

// Direct conversion
let hsba = HSBA(hue: 0.5, saturation: 0.8, brightness: 0.7, alpha: 1.0)
let rgbaFromHSBA = hsba.rgba
let color2 = Color(
    red: rgbaFromHSBA.red,
    green: rgbaFromHSBA.green,
    blue: rgbaFromHSBA.blue,
    opacity: rgbaFromHSBA.alpha
)
```

### Creating Colors from RGBA

```swift
// Extension method
extension Color {
    init(rgba: RGBA) {
        self.init(
            red: Double(rgba.red),
            green: Double(rgba.green),
            blue: Double(rgba.blue),
            opacity: Double(rgba.alpha)
        )
    }
}

// Usage
let rgba = RGBA(red: 0.8, green: 0.4, blue: 0.2, alpha: 1.0)
let color = Color(rgba: rgba)
```

## Random Color Generation

Generate random colors for testing and UI elements:

```swift
import SwiftUI
import ColorUtilities

// Fully random color
let randomColor = Color.random()

// Random with constrained brightness
let brightColor = Color.random(brightness: 0.8...1.0)

// Random with constrained saturation
let vibrantColor = Color.random(saturation: 0.7...1.0)

// Random with all constraints
let customRandom = Color.random(
    saturation: 0.6...0.9,
    brightness: 0.7...0.9,
    opacity: 1.0...1.0
)

// Random hue with fixed saturation and brightness
let randomHue = Color.randomHue(
    saturation: 0.8,
    brightness: 0.9,
    opacity: 1.0
)
```

## Hex String Support

### Creating Colors from Hex Strings

The Color extension provides hex string support through the Rainbow enum:

```swift
// Using Rainbow enum
let red = Color(Rainbow.red.hexString)
let blue = Color(Rainbow.blue.hexString)
let green = Color(Rainbow.green.hexString)

// Rainbow enum cases
enum Rainbow: CaseIterable {
    case red, orange, yellow, green, blue, indigo, violet
    
    var hexString: String {
        switch self {
        case .red: return "FF0000"
        case .orange: return "FF7F00"
        case .yellow: return "FFFF00"
        case .green: return "00FF00"
        case .blue: return "0000FF"
        case .indigo: return "4B0082"
        case .violet: return "9400D3"
        }
    }
}
```

## Color Utilities

### Alpha/Opacity Manipulation

Work with transparency:

```swift
let baseColor = Color.red
let rgba = RGBA(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.5)
let transparentRed = Color(rgba: rgba)

// Or using SwiftUI's opacity modifier
let semitransparent = baseColor.opacity(0.5)
```

### Color Space Manipulation

Transform colors using HSBA:

```swift
// Get base color as RGBA
let baseRGBA = RGBA(red: 0.6, green: 0.4, blue: 0.2, alpha: 1.0)
let hsba = baseRGBA.hsba

// Make brighter
let brighterHSBA = HSBA(
    hue: hsba.hue,
    saturation: hsba.saturation,
    brightness: min(hsba.brightness * 1.2, 1.0),
    alpha: hsba.alpha
)
let brighterColor = Color(rgba: brighterHSBA.rgba)

// Make more saturated
let vividHSBA = HSBA(
    hue: hsba.hue,
    saturation: 1.0,
    brightness: hsba.brightness,
    alpha: hsba.alpha
)
let vividColor = Color(rgba: vividHSBA.rgba)
```

## SwiftUI Views with Color Spaces

### Dynamic Color Views

Create views that respond to color space changes:

```swift
struct ColorTemperatureView: View {
    @State private var temperature: CGFloat = 6500
    
    var body: some View {
        VStack {
            let kelvin = Kelvin(degrees: temperature)
            let rgba = kelvin.rgba
            
            Rectangle()
                .fill(Color(rgba: rgba))
                .frame(height: 100)
            
            Slider(value: $temperature, in: 1200...12000)
            Text("\(Int(temperature))K")
        }
    }
}
```

### Color Swatch Grid

Display multiple color space values:

```swift
struct ColorSwatchGrid: View {
    let rgba: RGBA
    
    var body: some View {
        VStack(alignment: .leading) {
            ColorRow(label: "RGBA", color: Color(rgba: rgba))
            ColorRow(label: "HSBA", color: Color(rgba: rgba.hsba.rgba))
            ColorRow(label: "HSLA", color: Color(rgba: rgba.hsla.rgba))
            ColorRow(label: "CMYKA", color: Color(rgba: rgba.cmyka.rgba))
        }
    }
}

struct ColorRow: View {
    let label: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .frame(width: 80, alignment: .leading)
            Rectangle()
                .fill(color)
                .frame(height: 44)
                .cornerRadius(8)
        }
    }
}
```

## Color Schemes and Palettes

Generate color schemes programmatically:

```swift
struct ColorSchemeGenerator {
    static func analogous(base: HSBA, count: Int = 3, spread: CGFloat = 0.05) -> [Color] {
        var colors: [Color] = []
        let step = spread / CGFloat(count - 1)
        
        for i in 0..<count {
            let offset = -spread/2 + CGFloat(i) * step
            let hue = (base.hue + offset).truncatingRemainder(dividingBy: 1.0)
            let analogousHSBA = HSBA(
                hue: hue,
                saturation: base.saturation,
                brightness: base.brightness,
                alpha: base.alpha
            )
            colors.append(Color(rgba: analogousHSBA.rgba))
        }
        
        return colors
    }
    
    static func complementary(base: HSBA) -> Color {
        let complementaryHSBA = HSBA(
            hue: (base.hue + 0.5).truncatingRemainder(dividingBy: 1.0),
            saturation: base.saturation,
            brightness: base.brightness,
            alpha: base.alpha
        )
        return Color(rgba: complementaryHSBA.rgba)
    }
}
```

## Performance Considerations

- SwiftUI Color conversions happen at render time
- Cache computed colors when possible
- Use `@State` or `@Published` for dynamic color changes
- Consider using `ColorScheme` environment value for light/dark mode

## See Also

- <doc:UIKitIntegration> - UIKit color integration
- <doc:RGBA> - RGB color space
- <doc:HSBA> - HSB color space  
- <doc:Kelvin> - Color temperature
- [Apple Documentation: SwiftUI Color](https://developer.apple.com/documentation/swiftui/color)
