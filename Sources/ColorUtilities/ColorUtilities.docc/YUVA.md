# YUVA Color Space

Luma (Y), Blue-difference (U), Red-difference (V), Alpha color encoding system.

## Overview

YUVA (also known as YUV or YCbCr) separates image luminance (brightness) from chrominance (color information). Originally developed for analog television to maintain compatibility with black-and-white sets, it's now widely used in video compression and broadcasting.

## Mathematical Foundation

$$Y \in [0, 1], U \in [0, 1], V \in [0, 1], A \in [0, 1]$$

Where:
- **Y** (Luma): Perceived brightness, weighted combination of RGB
- **U** (Blue-difference): Blue chrominance, a scaled (B - Y) centered at 0.5
- **V** (Red-difference): Red chrominance, a scaled (R - Y) centered at 0.5
- **A** (Alpha): Opacity/transparency

### Conversion from RGB

$$Y = 0.299R + 0.587G + 0.114B$$
$$U = 0.5 + \frac{B - Y}{1.772}$$
$$V = 0.5 + \frac{R - Y}{1.402}$$

The divisors are $2(1 - 0.114)$ and $2(1 - 0.299)$. They scale U and V to span exactly [0, 1].

### Conversion to RGB

$$R = Y + 1.402(V - 0.5)$$
$$G = Y - 0.344136(U - 0.5) - 0.714136(V - 0.5)$$
$$B = Y + 1.772(U - 0.5)$$

## Usage

```swift
import ColorUtilities

// Create YUV color
let yuv = YUVA(y: 0.5, u: 0.3, v: 0.7, alpha: 1.0)

// Convert to RGB for display
let rgba = yuv.rgba

// Convert from RGB
let rgb = RGBA(red: 0.8, green: 0.4, blue: 0.2)
let yuv2 = rgb.yuva
```

## Common Use Cases

### Video Compression
YUV is fundamental to video encoding:
- JPEG compression
- MPEG video formats
- Broadcast television signals

### Chroma Subsampling
The separation of luma and chroma allows more efficient compression by reducing chroma resolution (human eyes are more sensitive to brightness than color):

- 4:4:4 - Full chroma resolution
- 4:2:2 - Half horizontal chroma resolution
- 4:2:0 - Quarter chroma resolution

### Image Processing
Luminance-based operations:

```swift
let color = RGBA(red: 0.8, green: 0.4, blue: 0.2)
let yuv = color.yuva

// Adjust brightness without changing color
let brighter = YUVA(y: yuv.y * 1.2, u: yuv.u, v: yuv.v, alpha: yuv.alpha)
let brighterRGB = brighter.rgba
```

## Advantages

- **Efficient compression**: Separates perceptually important (Y) from less important (UV) data
- **Bandwidth efficient**: Allows chroma subsampling
- **Perceptually based**: Y channel approximates human brightness perception
- **Standards compliant**: Used in ITU-R BT.601, BT.709, and other broadcast standards

## Limitations

- **Multiple standards**: YUV, YCbCr, YPbPr have slightly different definitions
- **Conversion required**: Must convert to RGB for display
- **Potential clipping**: Some YUV combinations produce out-of-gamut RGB values

## Implementation Notes

This implementation uses the ITU-R BT.601 standard coefficients (0.299, 0.587, 0.114), which are common in SD video. HD video typically uses BT.709 coefficients (0.2126, 0.7152, 0.0722).

Values are full range, as in [JPEG (JFIF)](https://www.w3.org/Graphics/JPEG/jfif3.pdf): Y, U and V each use all of [0, 1]. Broadcast video usually uses a limited range instead, such as 16-235 for 8-bit Y, and needs rescaling first.

## See Also

- <doc:RGBA> - For display and conversion
- [Wikipedia: YUV](https://en.wikipedia.org/wiki/YUV)
- [Wikipedia: YCbCr](https://en.wikipedia.org/wiki/YCbCr)
- [ITU-R BT.601](https://www.itu.int/rec/R-REC-BT.601/)
- [Chroma Subsampling](https://en.wikipedia.org/wiki/Chroma_subsampling)

## Topics

### Creating YUVA Colors

- ``YUVA/init(y:u:v:alpha:)``
- ``YUVA/init(y:u:v:)``

### Color Properties

- ``YUVA/y``
- ``YUVA/u``
- ``YUVA/v``
- ``YUVA/alpha``

### Color Space Conversions

- ``YUVA/rgba``
- ``YUVA/hsba``
- ``YUVA/hsla``
- ``YUVA/cmyka``
