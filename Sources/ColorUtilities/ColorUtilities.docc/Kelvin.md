# Kelvin Color Temperature

Color temperature representation in Kelvin degrees for lighting applications.

## Overview

The Kelvin color temperature scale represents the color of light emitted by an ideal blackbody radiator at a given temperature. This is crucial for lighting applications, allowing precise control of "warm" (lower Kelvin) to "cool" (higher Kelvin) light tones.

## Mathematical Foundation

Color temperature is measured in Kelvin (K), representing the absolute temperature of a theoretical blackbody radiator:

$$T \in [1200, 12000] \text{ Kelvin}$$

The relationship between temperature and RGB color is approximated using empirical formulas derived from the Planckian locus. This implementation uses Tanner Helland's algorithm with a transition at 6600K:

For $T < 6600K$:
- $R = 255$
- $G = 99.4708025861 \times \ln(T/100) - 161.1195681661$
- $B = 138.5177312231 \times \ln(T/100 - 10) - 305.0447927307$ (if $T > 1900K$)

For $T \geq 6600K$:
- $R = 329.698727446 \times (T/100 - 60)^{-0.1332047592}$
- $G = 288.1221695283 \times (T/100 - 60)^{-0.0755148492}$
- $B = 255$

## Usage

### Creating Kelvin Colors

```swift
import ColorUtilities

// Create from temperature
let warm = Kelvin(degrees: 2700)  // Tungsten bulb
let neutral = Kelvin(degrees: 5000)  // Noon daylight
let cool = Kelvin(degrees: 8000)  // Overcast sky

// Use predefined constants
let candle = Kelvin(degrees: Kelvin.candle)          // 1900K
let tungsten = Kelvin(degrees: Kelvin.tungsten)      // 2700K
let halogen = Kelvin(degrees: Kelvin.halogen)        // 3400K
let fluorescent = Kelvin(degrees: Kelvin.fluorescent) // 4200K
let sunlight = Kelvin(degrees: Kelvin.sunlight)      // 5500K
let daylight = Kelvin(degrees: Kelvin.daylight)      // 6500K
```

### Converting to RGB

```swift
let kelvin = Kelvin(degrees: 5000)
let rgba = kelvin.rgba

print("Red: \(rgba.red)")
print("Green: \(rgba.green)")
print("Blue: \(rgba.blue)")
```

### UIKit Integration

```swift
#if os(iOS)
import UIKit

// Convert Kelvin to UIColor
let kelvin = Kelvin(degrees: 6500)
let uiColor = kelvin.color

// Create UIColor directly from Kelvin
let warmLight = UIColor(kelvin: 2700, alpha: 1.0)
#endif
```

## Temperature Scale Reference

### Warm Temperatures (1200K - 3500K)
These produce orange-to-yellow tones, creating cozy, intimate atmospheres:

- **1200K**: Minimum supported (deep orange/red)
- **1900K** (Candle): Warm, flickering candle flame
- **2700K** (Tungsten): Standard incandescent bulb, warm and cozy
- **3000K**: Warm white, common in residential lighting
- **3400K** (Halogen): Slightly whiter than tungsten

### Neutral Temperatures (3500K - 5500K)
Balanced white light suitable for most applications:

- **4200K** (Fluorescent): Cool white fluorescent lighting
- **5000K**: Neutral white, common in office environments
- **5500K** (Sunlight): Direct midday sunlight

### Cool Temperatures (5500K - 12000K)
Blue-tinted light creating alert, energizing environments:

- **6500K** (Daylight): Standard illuminant D65, overcast daylight
- **7500K**: Cloudy sky
- **10000K**: Clear blue sky
- **12000K**: Maximum supported (deep blue)

## Common Use Cases

### Smart Lighting Control
Kelvin values are ideal for controlling smart bulbs and lighting systems:

```swift
// Morning routine - energizing cool light
let morningLight = Kelvin(degrees: 6500)

// Evening routine - relaxing warm light
let eveningLight = Kelvin(degrees: 2700)

// Transition between temperatures
func transitionLight(from start: CGFloat, to end: CGFloat, progress: CGFloat) -> Kelvin {
    let temp = start + (end - start) * progress
    return Kelvin(degrees: temp)
}
```

### Circadian Rhythm Support
Adjust color temperature throughout the day:

```swift
func colorTemperatureForTime(hour: Int) -> Kelvin {
    switch hour {
    case 0...6:   return Kelvin(degrees: 2000)  // Night - very warm
    case 7...9:   return Kelvin(degrees: 4000)  // Morning - neutral
    case 10...16: return Kelvin(degrees: 6500)  // Day - cool
    case 17...20: return Kelvin(degrees: 4000)  // Evening - neutral
    case 21...23: return Kelvin(degrees: 2700)  // Night - warm
    default:      return Kelvin(degrees: 2700)
    }
}
```

### Photography and Videography
Match lighting to ambient conditions:

```swift
// Indoor tungsten lighting
let indoor = Kelvin(degrees: 3200)

// Outdoor daylight
let outdoor = Kelvin(degrees: 5600)

// Shade (cooler than direct sunlight)
let shade = Kelvin(degrees: 7000)
```

## Advantages

- **Industry standard**: Kelvin is universally used in lighting
- **Perceptually meaningful**: "Warmer" and "cooler" map to actual color perception
- **Hardware control**: Many smart bulbs and LED strips use Kelvin values
- **Predictable**: Easy to interpolate between temperatures

## Limitations

- **RGB approximation**: The conversion to RGB is an approximation of the ideal blackbody spectrum
- **Gamut limitations**: Some Kelvin values produce colors outside the sRGB gamut
- **No off-locus colors**: Cannot represent colors that deviate from the Planckian locus (e.g., magenta lights)
- **Limited range**: Implementation supports 1200K-12000K, beyond which the approximation breaks down

## Implementation Notes

This implementation uses the Tanner Helland algorithm, which provides a good approximation of the Planckian locus across the supported temperature range. The algorithm:

1. Normalizes temperature by dividing by 100
2. Applies different formulas above and below 6600K
3. Clamps RGB values to [0, 255] and normalizes to [0, 1]

For more accuracy in critical applications, consider using CIE xy chromaticity coordinates with Robertson's method or the Krystek approximation.

## See Also

- <doc:RGBA> - Target color space for conversion
- <doc:KKelvin> - Enhanced implementation with detailed constants
- [Wikipedia: Color Temperature](https://en.wikipedia.org/wiki/Color_temperature)
- [Wikipedia: Planckian Locus](https://en.wikipedia.org/wiki/Planckian_locus)
- [Tanner Helland's Algorithm](https://tannerhelland.com/2012/09/18/convert-temperature-rgb-algorithm-code.html)
- [CIE Standard Illuminants](https://en.wikipedia.org/wiki/Standard_illuminant)

## Topics

### Creating Kelvin Colors

- ``Kelvin/init(degrees:)``

### Temperature Constants

- ``Kelvin/minimumDegrees``
- ``Kelvin/maximumDegrees``
- ``Kelvin/candle``
- ``Kelvin/tungsten``
- ``Kelvin/halogen``
- ``Kelvin/fluorescent``
- ``Kelvin/sunlight``
- ``Kelvin/daylight``

### Color Properties

- ``Kelvin/degrees``
- ``Kelvin/rgba``

### Static Methods

- ``Kelvin/colorWith(kelvin:)``
