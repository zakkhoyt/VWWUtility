//
//  YUVA.swift
//
//  Created by Zakk Hoyt on 10/22/16.
//  Copyright © 2016 Zakk Hoyt. All rights reserved.
//

import CoreGraphics

/// Represents the YUVA (Luma, Blue-difference, Red-difference, Alpha) color space.
///
/// YUVA (also known as YUV or YCbCr) separates image luminance (brightness) from chrominance
/// (color information). Widely used in video compression and broadcasting.
///
/// For detailed information about the YUV color space and its applications, see <doc:YUVA>.
///
/// - SeeAlso: <doc:YUVA>, <doc:RGBA>
public struct YUVA: Equatable, Sendable {
    // swiftlint:disable identifier_name
    public var y: CGFloat // intensity
    public var u: CGFloat // blue
    public var v: CGFloat // red

    public var alpha: CGFloat // alpha

    public init(y: CGFloat, u: CGFloat, v: CGFloat, alpha: CGFloat) {
        self.y = clip(y)
        self.u = clip(u)
        self.v = clip(v)
        self.alpha = clip(alpha)
    }

    public init(y: CGFloat, u: CGFloat, v: CGFloat) {
        self.init(y: y, u: u, v: v, alpha: 1.0)
    }

    public func description() -> String {
        "y: " + String(format: "%.2f", y) +
            "u: " + String(format: "%.2f", u) +
            "v: " + String(format: "%.2f", v) +
            "alpha: " + String(format: "%.2f", alpha)
    }
    
    /// The color in RGB, using the full-range ITU-R BT.601 matrix.
    ///
    /// Some YUV values have no RGB equivalent. Their components are clipped to `0...1`.
    public var rgba: RGBA {
        // https://www.w3.org/Graphics/JPEG/jfif3.pdf
        let blueDifference = u - 0.5
        let redDifference = v - 0.5
        let red = y + 1.402 * redDifference
        let green = y - 0.344136 * blueDifference - 0.714136 * redDifference
        let blue = y + 1.772 * blueDifference
        let rgba = RGBA(red: red, green: green, blue: blue, alpha: alpha)
        return rgba
    }

    public var hsba: HSBA {
        rgba.hsba
    }

    public var hsla: HSLA {
        rgba.hsla
    }

    public var cmyka: CMYKA {
        rgba.cmyka
    }
}

extension YUVA: ColorString {
    public func stringFor(type: ColorStringType) -> String {
        let format = type.format()
        let factor = type.factor()

        if type == .baseOne {
            let yString = String(format: format, y * factor)
            let uString = String(format: format, u * factor)
            let vString = String(format: format, v * factor)
            let alphaString = String(format: format, alpha * factor)
            let yuva = "YUVA: (\(yString), \(uString), \(vString), \(alphaString))"
            return yuva
        } else {
            let yString = String(format: format, Int(y * factor))
            let uString = String(format: format, Int(u * factor))
            let vString = String(format: format, Int(v * factor))
            let alphaString = String(format: format, Int(alpha * factor))
            let yuva = "YUVA: (\(yString), \(uString), \(vString), \(alphaString))"
            return yuva
        }
    }
    
    // swiftlint:enable identifier_name
}
