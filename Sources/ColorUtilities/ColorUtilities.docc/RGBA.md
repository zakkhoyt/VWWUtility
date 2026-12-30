# RGBA Color Space

Red, Green, Blue, Alpha additive color model.

## Overview

RGBA is an additive color model where colors are represented as combinations of red, green, and blue light intensities, plus an alpha channel for transparency. This is the most common color space for digital displays and image processing.

## Mathematical Foundation

In the RGBA color space, each component is typically normalized to the range [0, 1]:

$$R, G, B, A \in [0, 1]$$

Where:
- **R** (Red): Intensity of red light
- **G** (Green): Intensity of green light  
- **B** (Blue): Intensity of blue light
- **A** (Alpha): Opacity/transparency (0 = transparent, 1 = opaque)

## Usage

### Creating RGBA Colors

```swift
import ColorUtilities

// Create with all components
let color = RGBA(red: 0.75, green: 0.5, blue: 0.25, alpha: 1.0)

// Create without alpha (defaults to 1.0)
let opaqueColor = RGBA(red: 1.0, green: 0.0, blue: 0.0)

// Values are automatically clipped to [0, 1]
let clippedColor = RGBA(red: 1.5, green: -0.2, blue: 0.8)
// Results in: red=1.0, green=0.0, blue=0.8
```

### Color Conversions

RGBA can be converted to other color spaces:

```swift
let rgba = RGBA(red: 0.75, green: 0.5, blue: 0.25)

// Convert to HSB (Hue, Saturation, Brightness)
let hsba = rgba.hsba

// Convert to HSL (Hue, Saturation, Lightness)
let hsla = rgba.hsla

// Convert to CMYK (Cyan, Magenta, Yellow, Key/Black)
let cmyka = rgba.cmyka

// Convert to YUV (Luma, Chrominance)
let yuva = rgba.yuva
```

### UIKit Integration

```swift
#if os(iOS)
import UIKit

let rgba = RGBA(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)

// Convert to UIColor
let uiColor = rgba.color()

// Create from UIColor
let uiColor2 = UIColor(red: 0.8, green: 0.4, blue: 0.2, alpha: 1.0)
let rgba2 = uiColor2.rgba()
#endif
```

## Common Use Cases

### Display and Rendering
RGBA is the native color space for most displays and is ideal for:
- Screen rendering
- Image storage and manipulation
- Video processing
- GPU computations

### Color Mixing
Additive color mixing follows intuitive rules:
- Red (1, 0, 0) + Green (0, 1, 0) = Yellow (1, 1, 0)
- Red (1, 0, 0) + Blue (0, 0, 1) = Magenta (1, 0, 1)
- Green (0, 1, 0) + Blue (0, 0, 1) = Cyan (0, 1, 1)
- Red + Green + Blue = White (1, 1, 1)

### Alpha Blending
The alpha channel enables transparency effects:

```swift
let opaque = RGBA(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
let transparent = RGBA(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.5)
let fullyTransparent = RGBA(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.0)
```

## Advantages

- **Intuitive**: Directly represents how displays work
- **Efficient**: Native format for most graphics hardware
- **Universal**: Widely supported across platforms and applications
- **Direct control**: Easy to manipulate individual color channels

## Limitations

- **Non-perceptual**: Equal numeric changes don't correspond to equal perceived color changes
- **Not ideal for color selection**: Difficult to create harmonious color schemes by manipulating RGB values directly
- **Gamut dependent**: The actual colors depend on the display's color gamut

## Color String Representation

RGBA supports multiple string representations:

```swift
let rgba = RGBA(red: 0.5, green: 0.6, blue: 0.7, alpha: 0.8)

// Base 1 (0.0-1.0)
print(rgba.stringFor(type: .baseOne))
// Output: "RGBA: (0.50, 0.60, 0.70, 0.80)"

// Base 10 (0-255)
print(rgba.stringFor(type: .baseTen))
// Output: "RGBA: (127, 153, 178, 204)"

// Base 16 (0x00-0xFF)
print(rgba.stringFor(type: .baseSixteen))
// Output: "RGBA: (7F, 99, B2, CC)"
```

## See Also

- <doc:HSBA> - Better for color selection and manipulation
- <doc:CMYKA> - Better for printing applications
- <doc:Kelvin> - For color temperature representation
- [Wikipedia: RGB Color Model](https://en.wikipedia.org/wiki/RGB_color_model)
- [Wikipedia: Alpha Compositing](https://en.wikipedia.org/wiki/Alpha_compositing)

## Topics

### Creating RGBA Colors

- ``RGBA/init(red:green:blue:alpha:)``
- ``RGBA/init(red:green:blue:)``

### Color Properties

- ``RGBA/red``
- ``RGBA/green``
- ``RGBA/blue``
- ``RGBA/alpha``

### Color Space Conversions

- ``RGBA/hsba``
- ``RGBA/hsla``
- ``RGBA/cmyka``
- ``RGBA/yuva``

### String Representation

- ``RGBA/description()``
- ``RGBA/stringFor(type:)``
