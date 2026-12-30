# HSLA Color Space

Hue, Saturation, Lightness, Alpha color model.

## Overview

HSLA is a cylindrical color model similar to HSBA, but uses lightness instead of brightness. The lightness parameter makes it more symmetrical: pure colors occur at L=0.5, with L=0 being black and L=1 being white.

## Mathematical Foundation

$$H \in [0, 1], S \in [0, 1], L \in [0, 1], A \in [0, 1]$$

Where:
- **H** (Hue): Color type (same as HSBA)
- **S** (Saturation): Color intensity
- **L** (Lightness): Black (0) to white (1), pure colors at 0.5
- **A** (Alpha): Opacity/transparency

### Key Differences from HSBA

| Property | HSLA | HSBA |
|----------|------|------|
| Pure colors | L = 0.5, S = 1.0 | B = 1.0, S = 1.0 |
| Black | L = 0 (any S) | B = 0 (any S) |
| White | L = 1 (any S) | B = 1, S = 0 |
| Gray at 50% | L = 0.5, S = 0 | B = 0.5, S = 0 |

## Usage

```swift
import ColorUtilities

// Create HSL color
let hsl = HSLA(hue: 0.5, saturation: 0.6, lightness: 0.5, alpha: 1.0)

// Pure red
let red = HSLA(hue: 0.0, saturation: 1.0, lightness: 0.5)

// Convert to RGB
let rgba = hsl.rgba

// Make lighter/darker
let lighter = HSLA(hue: hsl.hue, saturation: hsl.saturation, lightness: 0.7)
let darker = HSLA(hue: hsl.hue, saturation: hsl.saturation, lightness: 0.3)
```

## Common Use Cases

### CSS Compatibility
HSLA matches CSS color specification, making it useful for web-related applications.

### Tints and Shades
Easy to create color tints (add white) and shades (add black):

```swift
let base = HSLA(hue: 0.6, saturation: 0.8, lightness: 0.5)

// Tint (lighter)
let tint = HSLA(hue: base.hue, saturation: base.saturation, lightness: 0.7)

// Shade (darker)
let shade = HSLA(hue: base.hue, saturation: base.saturation, lightness: 0.3)
```

## Advantages

- **CSS compatible**: Matches web standards
- **Symmetrical**: Equal treatment of light and dark
- **Intuitive tints/shades**: Easy to make colors lighter or darker

## Limitations

- **Not perceptually uniform**: Equal lightness changes don't always appear equal
- **Hue shifts**: Adjusting lightness can sometimes cause perceived hue shifts

## See Also

- <doc:HSBA> - Alternative hue-based model
- <doc:RGBA> - For display and rendering
- [Wikipedia: HSL and HSV](https://en.wikipedia.org/wiki/HSL_and_HSV)
- [CSS Color Module Level 4](https://www.w3.org/TR/css-color-4/)

## Topics

### Creating HSLA Colors

- ``HSLA/init(hue:saturation:lightness:alpha:)``
- ``HSLA/init(hue:saturation:lightness:)``

### Color Properties

- ``HSLA/hue``
- ``HSLA/saturation``
- ``HSLA/lightness``
- ``HSLA/alpha``

### Color Space Conversions

- ``HSLA/rgba``
- ``HSLA/hsba``
- ``HSLA/cmyka``
- ``HSLA/yuva``
