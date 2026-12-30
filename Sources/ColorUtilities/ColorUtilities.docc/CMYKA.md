# CMYKA Color Space

Cyan, Magenta, Yellow, Black (Key), Alpha subtractive color model.

## Overview

CMYKA is a subtractive color model primarily used in printing. Unlike RGB which adds light, CMYK subtracts light by using inks that absorb specific wavelengths. The "K" (Key) represents black ink, added for practical and economic reasons in printing.

## Mathematical Foundation

$$C, M, Y, K, A \in [0, 1]$$

Where:
- **C** (Cyan): Cyan ink amount (absorbs red light)
- **M** (Magenta): Magenta ink amount (absorbs green light)
- **Y** (Yellow): Yellow ink amount (absorbs blue light)
- **K** (Key/Black): Black ink amount
- **A** (Alpha): Opacity/transparency

### Conversion from RGB

The basic conversion (without under-color removal):

$$K = 1 - \max(R, G, B)$$

If $K < 1$:
$$C = \frac{1 - R - K}{1 - K}$$
$$M = \frac{1 - G - K}{1 - K}$$
$$Y = \frac{1 - B - K}{1 - K}$$

### Conversion to RGB

$$R = (1 - C) \times (1 - K)$$
$$G = (1 - M) \times (1 - K)$$
$$B = (1 - Y) \times (1 - K)$$

## Usage

```swift
import ColorUtilities

// Create CMYK color
let cmyk = CMYKA(cyan: 0.5, magenta: 0.3, yellow: 0.1, black: 0.2, alpha: 1.0)

// Convert to RGB for display
let rgba = cmyk.rgba

// Convert from RGB
let rgb = RGBA(red: 0.8, green: 0.4, blue: 0.2)
let cmyk2 = rgb.cmyka
```

## Common Use Cases

### Printing
CMYKA is the standard for professional printing:
- Magazines
- Brochures
- Posters
- Commercial print materials

### Color Separation
Prepare images for four-color printing process.

## Advantages

- **Printing standard**: Universal in print industry
- **Cost effective**: Uses four inks to reproduce most colors
- **Black preservation**: Maintains rich blacks better than RGB mixing

## Limitations

- **Smaller gamut**: Cannot reproduce all RGB colors
- **Not for displays**: Must convert to RGB for screen display
- **Context dependent**: Results vary with paper type and ink

## See Also

- <doc:RGBA> - For display and conversion
- [Wikipedia: CMYK Color Model](https://en.wikipedia.org/wiki/CMYK_color_model)

## Topics

### Creating CMYKA Colors

- ``CMYKA/init(cyan:magenta:yellow:black:alpha:)``
- ``CMYKA/init(cyan:magenta:yellow:black:)``

### Color Properties

- ``CMYKA/cyan``
- ``CMYKA/magenta``
- ``CMYKA/yellow``
- ``CMYKA/black``
- ``CMYKA/alpha``

### Color Space Conversions

- ``CMYKA/rgba``
- ``CMYKA/hsba``
- ``CMYKA/hsla``
- ``CMYKA/yuva``
