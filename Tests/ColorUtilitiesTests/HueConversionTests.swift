//
// HueConversionTests.swift
//

@testable import ColorUtilities
import CoreGraphics
import Testing

@Suite("Hue, shared by HSBA and HSLA")
struct HueConversionTests {
    @Test("Known hues around the color wheel", arguments: [
        ("red", RGBA(red: 1, green: 0, blue: 0), 0),
        ("orange", RGBA(red: 1, green: 0.5, blue: 0), 30),
        ("yellow", RGBA(red: 1, green: 1, blue: 0), 60),
        ("green", RGBA(red: 0, green: 1, blue: 0), 120),
        ("cyan", RGBA(red: 0, green: 1, blue: 1), 180),
        ("blue", RGBA(red: 0, green: 0, blue: 1), 240),
        ("violet", RGBA(red: 0.5, green: 0, blue: 1), 270),
        ("magenta", RGBA(red: 1, green: 0, blue: 1), 300),
        ("rose", RGBA(red: 1, green: 0, blue: 0.5), 330),
        ("pastel pink", RGBA(red: 1, green: 0.5, blue: 0.75), 330)
    ] as [(String, RGBA, CGFloat)])
    func knownHue(name: String, rgba: RGBA, degrees: CGFloat) {
        #expect(closeEnough(value: rgba.hsba.hue, expected: by360(degrees), tolerance: 0.0001))
        #expect(closeEnough(value: rgba.hsla.hue, expected: by360(degrees), tolerance: 0.0001))
    }

    @Test("A hue just below red wraps to the top of the range")
    func wrapsBelowRed() {
        let rgba = RGBA(red: 1, green: 0, blue: 0.01)
        #expect(abs(rgba.hsba.hue - (1 - 0.01 / 6)) < 0.0001)
        #expect(abs(rgba.hsla.hue - (1 - 0.01 / 6)) < 0.0001)
    }

    @Test("Gray has no hue or saturation")
    func gray() {
        let gray = RGBA(red: 0.5, green: 0.5, blue: 0.5)
        #expect(gray.hsba == HSBA(hue: 0, saturation: 0, brightness: 0.5))
        #expect(gray.hsla == HSLA(hue: 0, saturation: 0, lightness: 0.5))
    }

    @Test("Hue 0 and hue 1 are both red")
    func fullTurn() {
        #expect(HSBA(hue: 1, saturation: 1, brightness: 1).rgba.isClose(to: HSBA(hue: 0, saturation: 1, brightness: 1).rgba))
        #expect(HSLA(hue: 1, saturation: 1, lightness: 0.5).rgba.isClose(to: HSLA(hue: 0, saturation: 1, lightness: 0.5).rgba))
    }
}
