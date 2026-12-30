//
//  Kelvin.swift
//  ColorUtilities
//
//
import CoreGraphics

/// Represents a correlated color temperature (CCT) expressed in Kelvin with enhanced documentation.
/// exposes convenience presets plus an sRGB approximation.

/// KKelvin is an enhanced version of the Kelvin type, featuring detailed documentation,
/// well-organized constants, and clear implementation of the Planckian locus approximation.
///
///

///  For comprehensive information about the implementation, algorithm details, and when to use
///  KKelvin vs Kelvin, see <doc:KKelvin>.
///
///  Derived from Kelvin.swift (2018) with expanded documentation, constants, and
///  guidance on the Planckian locus approximation used for RGB conversion.
///
///  **References**
///  - [Tanner Helland, "Convert Between Color Temperatures and RGB" (2012)](https://tannerhelland.com/2012/09/18/convert-temperature-rgb-algorithm-code.html)
///  - [Neil Bartlett port of the algorithm (gist)](https://gist.github.com/paulkaplan/5184275)
///  - [Wikipedia, "Planckian Locus"](https://en.wikipedia.org/wiki/Planckian_locus)
///
/// ```text
/// Kelvin degrees (K)
///   └─ divide by 100 → normalizedTemp
///        ├─ normalizedTemp < 66:   R = 255, G = a·ln(normalizedTemp)+b, B = 0 | c·ln(normalizedTemp-10)+d
///        └─ otherwise:              R = e·(normalizedTemp-60)^f, G = g·(normalizedTemp-60)^h, B = 255
///   └─ clamp each to 0…255 and scale to 0…1 for sRGB
/// ```
///
/// This approximates the Planckian locus using Helland’s empirical fits.
public struct KKelvin: Equatable, Sendable {
    /// Namespace for all literal values so that future adjustments are easy to audit.
    public enum Constant {
        /// Physical minimum for most practical warm emitters (candle flame) in consumer lighting.
        /// Values below this tend to fall outside the sRGB gamut anyway.
        public static let minimumDegrees: CGFloat = 1200
        /// We rarely exceed 12,000K for architectural lighting; beyond this the curve saturates to blue.
        public static let maximumDegrees: CGFloat = 12000

        /// Handy presets for UX copy and QA scenarios.
        public enum Preset {
            /// Candle light ~1900K, see IES Lighting Handbook table 10-2.
            public static let candle: CGFloat = 1900
            /// Incandescent tungsten filament typical 2700K.
            public static let tungsten: CGFloat = 2700
            /// Halogen bulbs run hotter (~3400K) resulting in a whiter appearance.
            public static let halogen: CGFloat = 3400
            /// Cool white fluorescent tubes cluster around 4200K.
            public static let fluorescent: CGFloat = 4200
            /// Direct sunlight at noon ~5500K.
            public static let sunlight: CGFloat = 5500
            /// Overcast daylight standard illuminant D65 ~6500K.
            public static let daylight: CGFloat = 6500
        }

        /// Constants sourced from the Tanner Helland empirical fit.
        public enum Curve {
            public static let kelvinNormalization: CGFloat = 100

            /// When temp < 6600K the red channel saturates.
            public static let lowTempRed: CGFloat = 255
            /// Natural log coefficients for green when temp < 6600K.
            public static let greenLogMultiplier: CGFloat = 99.4708025861
            public static let greenLogOffset: CGFloat = -161.1195681661
            /// Natural log coefficients for blue segment when 1900K < temp < 6600K.
            public static let blueLogMultiplier: CGFloat = 138.5177312231
            public static let blueLogOffset: CGFloat = -305.0447927307

            /// Power curve coefficients when temp >= 6600K.
            public static let redPowerMultiplier: CGFloat = 329.698727446
            public static let redPowerExponent: CGFloat = -0.1332047592
            public static let greenPowerMultiplier: CGFloat = 288.1221695283
            public static let greenPowerExponent: CGFloat = -0.0755148492
        }
    }

    public private(set) var degrees: CGFloat

    public init(degrees: CGFloat) {
        // Clamp to supported range so the approximation never feeds nonsense into pow/log.
        self.degrees = max(Constant.minimumDegrees, min(Constant.maximumDegrees, degrees))
    }

    // TODO: Add init(color: UIColor) using inverse CIE xy -> Kelvin approximation (McCamy or Robertson).

    /// sRGB-like approximation (values normalized to 0…1) computed via empirical fits.
    ///
    /// Notes:
    /// - This assumes illuminants on the Planckian locus and ignores Duv offsets.
    /// - The formulas were tuned for the 1000K-40000K span but clamp to 1200K-12000K for LED relevance.
    /// - Consider moving the math to SIMD once we batch-convert temperature ramps.
    public var rgba: RGBA {
        // Algorithm described by Helland converts Kelvin to linear RGB by splitting
        // at 6600K (temp = 66 after dividing by 100). Below that we use log curves,
        // above that we use inverse power curves.
        let normalizedTemp = degrees / Constant.Curve.kelvinNormalization
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0

        if normalizedTemp < 66 {
            red = Constant.Curve.lowTempRed

            green = normalizedTemp
            green = Constant.Curve.greenLogMultiplier * log(green) + Constant.Curve.greenLogOffset

            if normalizedTemp <= 19 {
                blue = 0
            } else {
                blue = normalizedTemp - 10
                blue = Constant.Curve.blueLogMultiplier * log(blue) + Constant.Curve.blueLogOffset
            }
        } else {
            let adjusted = normalizedTemp - 60
            red = Constant.Curve.redPowerMultiplier * pow(adjusted, Constant.Curve.redPowerExponent)
            green = Constant.Curve.greenPowerMultiplier * pow(adjusted, Constant.Curve.greenPowerExponent)
            blue = Constant.Curve.lowTempRed
        }

        // Clamp to displayable sRGB range and normalize to 0-1 float components.
        red = max(0, min(Constant.Curve.lowTempRed, red)) / Constant.Curve.lowTempRed
        green = max(0, min(Constant.Curve.lowTempRed, green)) / Constant.Curve.lowTempRed
        blue = max(0, min(Constant.Curve.lowTempRed, blue)) / Constant.Curve.lowTempRed

        return RGBA(red: red, green: green, blue: blue, alpha: 1)
    }
}

// MARK: - Future Work & Alternatives

//
// 1. Accuracy improvements: convert Kelvin -> CIE 1931 xy (via Robertson's method or
//    Krystek approximation) and then xyY -> linear RGB -> gamma. Provides better results
//    near 5000K-7000K where Helland's fit drifts.
// 2. GPU interpolation: precompute a LUT (e.g., 512 entries) and interpolate to remove
//    runtime pow/log usage on embedded hardware.
// 3. True spectral integration: integrate the blackbody spectral power distribution and
//    multiply by the color matching functions. More expensive but authoritative; see
//    Wyszecki & Stiles "Color Science".
// 4. Inversion utility: provide Kelvin(degrees:).init(color:) using McCamy's formula to
//    round-trip UI controls that start from RGB hues rather than the slider.
//
// Alternative implementations worth exploring:
// - Use CoreImage's CIColorCube or CIVector conversions to offload math to Metal.
// - Leverage ColorSync APIs to move between illuminants and device color spaces without
//   hand-written approximations.

/// - SeeAlso: <doc:KKelvin>, <doc:Kelvin>, <doc:RGBA>
