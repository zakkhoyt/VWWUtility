# HSBA Color Space

Hue, Saturation, Brightness (also called Value), Alpha color model.

## Overview

HSBA (also known as HSV - Hue, Saturation, Value) is a cylindrical color model that represents colors in terms of their hue (color type), saturation (color intensity), and brightness (lightness). This model is more intuitive for color selection and manipulation than RGB.

## Mathematical Foundation

HSBA represents colors in a cylindrical coordinate system:

$$H \in [0, 1], S \in [0, 1], B \in [0, 1], A \in [0, 1]$$

Where:
- **H** (Hue): The color type, represented as an angle normalized to [0, 1] (0° = red, 120° = green, 240° = blue, 360°/0° = red again)
- **S** (Saturation): Color intensity from gray (0) to pure color (1)
- **B** (Brightness/Value): Darkness to lightness from black (0) to full brightness (1)
- **A** (Alpha): Opacity/transparency

### Conversion from RGB

With $M = \max(R, G, B)$, $m = \min(R, G, B)$ and $\Delta = M - m$:

$$V = M$$
$$S = \begin{cases} 0 & M = 0 \\ \Delta / M & \text{otherwise} \end{cases}$$
$$H = \frac{1}{6} \times \begin{cases} (G - B) / \Delta & M = R \\ 2 + (B - R) / \Delta & M = G \\ 4 + (R - G) / \Delta & M = B \end{cases}$$

When $\Delta = 0$ the color is gray and H is reported as 0. When red is the largest component and $B > G$, the formula gives a negative H. Adding 1 wraps it into the magenta-to-red end of the range, so (1, 0, 1) has a hue of 5/6 (300°).

### Conversion to RGB

The conversion from HSB to RGB uses the following algorithm:

When $S = 0$ (grayscale):
$$R = G = B = V$$

Otherwise:
1. $h' = H \times 6$
2. $i = \lfloor h' \rfloor$
3. $f = h' - i$
4. $p = V \times (1 - S)$
5. $q = V \times (1 - S \times f)$
6. $t = V \times (1 - S \times (1 - f))$

Then select RGB based on $i \mod 6$:
- $i = 0$: $(V, t, p)$
- $i = 1$: $(q, V, p)$
- $i = 2$: $(p, V, t)$
- $i = 3$: $(p, q, V)$
- $i = 4$: $(t, p, V)$
- $i = 5$: $(V, p, q)$

## Usage

### Creating HSBA Colors

```swift
import ColorUtilities

// Create with all components
let color = HSBA(hue: 0.5, saturation: 0.6, brightness: 0.7, alpha: 1.0)

// Create without alpha (defaults to 1.0)
let opaqueColor = HSBA(hue: 0.0, saturation: 1.0, brightness: 1.0)

// Hue wraps at 1.0 (360°)
let red1 = HSBA(hue: 0.0, saturation: 1.0, brightness: 1.0)
let red2 = HSBA(hue: 1.0, saturation: 1.0, brightness: 1.0)
// Both produce red
```

### Understanding Hue Values

Hue is represented as a normalized value [0, 1] that maps to degrees [0°, 360°]:

```swift
let red = HSBA(hue: 0.0, saturation: 1.0, brightness: 1.0)      // 0° - Red
let yellow = HSBA(hue: 1.0/6.0, saturation: 1.0, brightness: 1.0)  // 60° - Yellow
let green = HSBA(hue: 1.0/3.0, saturation: 1.0, brightness: 1.0)   // 120° - Green
let cyan = HSBA(hue: 0.5, saturation: 1.0, brightness: 1.0)        // 180° - Cyan
let blue = HSBA(hue: 2.0/3.0, saturation: 1.0, brightness: 1.0)    // 240° - Blue
let magenta = HSBA(hue: 5.0/6.0, saturation: 1.0, brightness: 1.0) // 300° - Magenta
```

### Manipulating Colors

HSBA makes it easy to create color variations:

```swift
let baseColor = HSBA(hue: 0.6, saturation: 0.8, brightness: 0.7)

// Make lighter
let lighter = HSBA(hue: baseColor.hue, saturation: baseColor.saturation, brightness: 0.9)

// Make more saturated
let vivid = HSBA(hue: baseColor.hue, saturation: 1.0, brightness: baseColor.brightness)

// Shift hue for complementary color
let complementary = HSBA(
    hue: (baseColor.hue + 0.5).truncatingRemainder(dividingBy: 1.0),
    saturation: baseColor.saturation,
    brightness: baseColor.brightness
)
```

### Color Conversions

```swift
let hsba = HSBA(hue: 0.5, saturation: 0.6, brightness: 0.7)

// Convert to RGB
let rgba = hsba.rgba

// Convert to other spaces
let hsla = hsba.hsla
let cmyka = hsba.cmyka
let yuva = hsba.yuva
```

## Common Use Cases

### Color Pickers
HSBA is ideal for user-facing color selection interfaces:
- **Hue slider**: Select the base color
- **Saturation slider**: Adjust color intensity
- **Brightness slider**: Adjust darkness/lightness

### Color Schemes
Easy to create harmonious color schemes:

```swift
// Analogous colors (adjacent hues)
let base = HSBA(hue: 0.5, saturation: 0.7, brightness: 0.8)
let analogous1 = HSBA(hue: 0.45, saturation: 0.7, brightness: 0.8)
let analogous2 = HSBA(hue: 0.55, saturation: 0.7, brightness: 0.8)

// Triadic colors (120° apart)
let triadic1 = HSBA(hue: (base.hue + 1.0/3.0).truncatingRemainder(dividingBy: 1.0),
                     saturation: base.saturation, brightness: base.brightness)
let triadic2 = HSBA(hue: (base.hue + 2.0/3.0).truncatingRemainder(dividingBy: 1.0),
                     saturation: base.saturation, brightness: base.brightness)
```

### Lighting Effects
Adjust brightness without changing hue:

```swift
let fullBright = HSBA(hue: 0.1, saturation: 0.9, brightness: 1.0)
let dimmed = HSBA(hue: 0.1, saturation: 0.9, brightness: 0.3)
```

## Advantages

- **Intuitive**: Matches human perception of color properties
- **Easy manipulation**: Simple to create color variations
- **Color selection**: Ideal for color picker interfaces

## Limitations

- **Not perceptually uniform**: Equal numeric changes in hue, saturation or brightness don't correspond to equal perceived changes
- **Singularity**: Hue is undefined when saturation is 0 (grayscale)
- **Conversion overhead**: Requires conversion to/from RGB for display

## Differences from HSL

While similar, HSBA and HSLA differ in how they represent lightness:
- **HSBA**: Brightness = 0 is always black, brightness = 1 with saturation = 1 gives pure colors
- **HSLA**: Lightness = 0 is black, lightness = 1 is white, lightness = 0.5 gives pure colors

## See Also

- <doc:RGBA> - For display and rendering
- <doc:HSLA> - Alternative hue-based representation
- <doc:Kelvin> - For color temperature
- [Wikipedia: HSL and HSV](https://en.wikipedia.org/wiki/HSL_and_HSV)
- [Color Theory Basics](https://www.colormatters.com/color-and-design/basic-color-theory)

## Topics

### Creating HSBA Colors

- ``HSBA/init(hue:saturation:brightness:alpha:)``
- ``HSBA/init(hue:saturation:brightness:)``

### Color Properties

- ``HSBA/hue``
- ``HSBA/saturation``
- ``HSBA/brightness``
- ``HSBA/alpha``

### Color Space Conversions

- ``HSBA/rgba``
- ``HSBA/hsla``
- ``HSBA/cmyka``
- ``HSBA/yuva``

### String Representation

- ``HSBA/description()``
- ``HSBA/stringFor(type:)``
