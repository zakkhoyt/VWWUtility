//
// ColorTypeTests.swift
//

@testable import ColorUtilities
import CoreGraphics
import SwiftUI
import Testing

@Suite("Color types")
struct ColorTypeTests {
    @Test("Components are clipped to 0...1")
    func clipping() {
        #expect(RGBA(red: 1.5, green: -0.2, blue: 0.5, alpha: 2) == RGBA(red: 1, green: 0, blue: 0.5))
        #expect(HSBA(hue: 1.5, saturation: 1.2, brightness: -0.1) == HSBA(hue: 1, saturation: 1, brightness: 0))
        #expect(CMYKA(cyan: 1.5, magenta: -0.2, yellow: 0.7, black: 2) == CMYKA(cyan: 1, magenta: 0, yellow: 0.7, black: 1))
    }

    @Test("CMYK primaries", arguments: [
        (CMYKA(cyan: 1, magenta: 0, yellow: 0, black: 0), RGBA(red: 0, green: 1, blue: 1)),
        (CMYKA(cyan: 0, magenta: 1, yellow: 0, black: 0), RGBA(red: 1, green: 0, blue: 1)),
        (CMYKA(cyan: 0, magenta: 0, yellow: 1, black: 0), RGBA(red: 1, green: 1, blue: 0)),
        (CMYKA(cyan: 0, magenta: 0, yellow: 0, black: 1), RGBA(red: 0, green: 0, blue: 0))
    ])
    func cmykPrimaries(cmyka: CMYKA, rgba: RGBA) {
        #expect(cmyka.rgba.isClose(to: rgba))
    }

    @Test("String formats")
    func stringFormats() {
        let rgba = RGBA(red: 0.5, green: 0.6, blue: 0.7, alpha: 0.8)
        #expect(rgba.stringFor(type: .baseOne) == "RGBA: (0.50, 0.60, 0.70, 0.80)")
        #expect(RGBA(red: 1, green: 0, blue: 0).stringFor(type: .baseSixteen) == "RGBA: (FF, 00, 00, FF)")
        #expect(HSBA(hue: 0.5, saturation: 1, brightness: 1).stringFor(type: .baseOne).contains("180.0°"))
    }

    @Test("Interpolation")
    func interpolation() {
        let black = RGBA(red: 0, green: 0, blue: 0, alpha: 0)
        let orange = RGBA(red: 1, green: 0.5, blue: 0)
        #expect(black.interpolating(portion: 0.5, rgba: orange).isClose(to: RGBA(red: 0.5, green: 0.25, blue: 0)))
        #expect(black.interpolating(portion: 0.5, rgba: orange, includeAlpha: true).isClose(to: RGBA(red: 0.5, green: 0.25, blue: 0, alpha: 0.5)))
    }

    @Test("Hex strings with and without a leading #", arguments: ["FF8000", "#FF8000"])
    func hexString(hex: String) {
        #expect(hex.hexStringValue == 0xFF8000)
    }

    @Test("Every named rainbow color is valid hex", arguments: ROYGBIV.allCases)
    func rainbowHex(color: ROYGBIV) {
        let isHex = color.hexString.allSatisfy(\.isHexDigit)
        #expect(isHex)
        #expect(color.hexString.count == 6)
    }
}
