//
// RoundTripTests.swift
//

import ColorUtilities
import Testing

@Suite("Converting from RGBA and back returns the original color")
struct RoundTripTests {
    @Test func hsba() { #expect(mismatches { $0.hsba.rgba }.isEmpty) }
    @Test func hsla() { #expect(mismatches { $0.hsla.rgba }.isEmpty) }
    @Test func cmyka() { #expect(mismatches { $0.cmyka.rgba }.isEmpty) }
    @Test func yuva() { #expect(mismatches { $0.yuva.rgba }.isEmpty) }

    @Test("Alpha survives every conversion")
    func alpha() {
        let original = RGBA(red: 0.75, green: 0.5, blue: 0.25, alpha: 0.4)
        for converted in [original.hsba.rgba, original.hsla.rgba, original.cmyka.rgba, original.yuva.rgba] {
            #expect(converted.isClose(to: original))
        }
    }

    private func mismatches(_ roundTrip: (RGBA) -> RGBA) -> [RGBA] {
        RGBA.testGrid.filter { !roundTrip($0).isClose(to: $0) }
    }
}
