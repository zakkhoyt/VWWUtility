# KKelvin - Enhanced Color Temperature

Enhanced Kelvin implementation with comprehensive documentation and constants.

## Overview

KKelvin is an enhanced version of the Kelvin color temperature type, featuring detailed documentation, well-organized constants, and clear implementation of the Planckian locus approximation algorithm.

## Key Improvements

KKelvin provides several enhancements over the basic Kelvin implementation:

1. **Organized Constants**: All magic numbers are documented and organized in a nested `Constant` structure
2. **Preset Temperatures**: Common lighting temperatures grouped in `Constant.Preset`
3. **Algorithm Documentation**: Detailed inline documentation of the conversion algorithm
4. **Clamping**: Automatic temperature clamping to supported range

## Mathematical Foundation

The implementation uses the Tanner Helland empirical fit of the Planckian locus, which splits at 6600K:

### For Temperatures Below 6600K

$$\text{temp} = T / 100$$

- $R = 255$ (red saturates)
- $G = 99.4708025861 \times \ln(\text{temp}) - 161.1195681661$
- $B = 138.5177312231 \times \ln(\text{temp} - 10) - 305.0447927307$ (for temp > 19)

### For Temperatures 6600K and Above

$$\text{adjusted} = \text{temp} - 60$$

- $R = 329.698727446 \times \text{adjusted}^{-0.1332047592}$
- $G = 288.1221695283 \times \text{adjusted}^{-0.0755148492}$
- $B = 255$ (blue saturates)

All values are then clamped to [0, 255] and normalized to [0, 1] for sRGB.

## Usage

### Using Preset Constants

```swift
import ColorUtilities

// Access presets through organized structure
let candle = KKelvin(degrees: KKelvin.Constant.Preset.candle)          // 1900K
let tungsten = KKelvin(degrees: KKelvin.Constant.Preset.tungsten)      // 2700K
let halogen = KKelvin(degrees: KKelvin.Constant.Preset.halogen)        // 3400K
let fluorescent = KKelvin(degrees: KKelvin.Constant.Preset.fluorescent) // 4200K
let sunlight = KKelvin(degrees: KKelvin.Constant.Preset.sunlight)      // 5500K
let daylight = KKelvin(degrees: KKelvin.Constant.Preset.daylight)      // 6500K
```

### Automatic Clamping

```swift
// Values outside range are automatically clamped
let tooLow = KKelvin(degrees: 500)   // Clamped to 1200K
let tooHigh = KKelvin(degrees: 20000) // Clamped to 12000K

print(tooLow.degrees)  // 1200
print(tooHigh.degrees) // 12000
```

### Converting to RGB

```swift
let kelvin = KKelvin(degrees: KKelvin.Constant.Preset.sunlight)
let rgba = kelvin.rgba

// Result approximates midday sunlight color
print("Red: \(rgba.red), Green: \(rgba.green), Blue: \(rgba.blue)")
```

## Constant Organization

### Temperature Bounds

```swift
KKelvin.Constant.minimumDegrees  // 1200K - Physical minimum for consumer lighting
KKelvin.Constant.maximumDegrees  // 12000K - Beyond this, sRGB gamut is exceeded
```

### Lighting Presets

All common lighting temperature presets are available in `KKelvin.Constant.Preset`:

| Preset | Temperature | Description |
|--------|-------------|-------------|
| `candle` | 1900K | Candle flame, very warm |
| `tungsten` | 2700K | Incandescent bulb, warm |
| `halogen` | 3400K | Halogen lamp, neutral warm |
| `fluorescent` | 4200K | Cool white fluorescent |
| `sunlight` | 5500K | Direct noon sunlight |
| `daylight` | 6500K | Overcast daylight (D65) |

### Algorithm Curve Constants

All empirical coefficients are documented in `KKelvin.Constant.Curve`:

- `kelvinNormalization`: Division factor (100)
- `lowTempRed`: Saturated red value for T < 6600K
- `greenLogMultiplier`, `greenLogOffset`: Green channel log curve
- `blueLogMultiplier`, `blueLogOffset`: Blue channel log curve
- `redPowerMultiplier`, `redPowerExponent`: Red channel power curve for T ≥ 6600K
- `greenPowerMultiplier`, `greenPowerExponent`: Green channel power curve for T ≥ 6600K

## Implementation Quality

### Documentation

Every constant includes:
- Physical interpretation
- Source references
- Usage guidelines
- Typical values

### Type Safety

```swift
// All constants are statically typed and organized
let temp: CGFloat = KKelvin.Constant.Preset.tungsten
let min: CGFloat = KKelvin.Constant.minimumDegrees
```

### Future-Proof Design

The nested constant structure makes it easy to:
- Add new presets
- Update algorithm constants
- Maintain backward compatibility

## When to Use KKelvin vs Kelvin

- Use **KKelvin** when:
  - You need clear, self-documenting code
  - You want organized access to presets
  - You're implementing new lighting features
  
- Use **Kelvin** when:
  - You need legacy compatibility
  - Code size is critical
  - Simple temperature storage is sufficient

## See Also

- <doc:Kelvin> - Basic Kelvin implementation
- <doc:RGBA> - Target color space for conversion
- [Wikipedia: Color Temperature](https://en.wikipedia.org/wiki/Color_temperature)
- [Tanner Helland's Algorithm](https://tannerhelland.com/2012/09/18/convert-temperature-rgb-algorithm-code.html)
- [Planckian Locus](https://en.wikipedia.org/wiki/Planckian_locus)

## Topics

### Creating KKelvin Colors

- ``KKelvin/init(degrees:)``

### Constants

- ``KKelvin/Constant``
- ``KKelvin/Constant/minimumDegrees``
- ``KKelvin/Constant/maximumDegrees``
- ``KKelvin/Constant/Preset``
- ``KKelvin/Constant/Curve``

### Color Properties

- ``KKelvin/degrees``
- ``KKelvin/rgba``
