//
// YUVATests.swift
//

import ColorUtilities
import CoreGraphics
import Testing

@Suite("YUVA uses the full-range BT.601 matrix")
struct YUVATests {
    @Test("RGB primaries", arguments: [
        (RGBA(red: 1, green: 0, blue: 0), 0.299, 0.331264, 1.0),
        (RGBA(red: 0, green: 1, blue: 0), 0.587, 0.168736, 0.081312),
        (RGBA(red: 0, green: 0, blue: 1), 0.114, 1.0, 0.418688),
        (RGBA(red: 1, green: 1, blue: 1), 1.0, 0.5, 0.5),
        (RGBA(red: 0, green: 0, blue: 0), 0.0, 0.5, 0.5)
    ] as [(RGBA, CGFloat, CGFloat, CGFloat)])
    func fromRGBA(rgba: RGBA, y: CGFloat, u: CGFloat, v: CGFloat) {
        let yuva = rgba.yuva
        #expect(abs(yuva.y - y) < 0.0001)
        #expect(abs(yuva.u - u) < 0.0001)
        #expect(abs(yuva.v - v) < 0.0001)
    }

    @Test("V moves red and green only")
    func redDifference() {
        let expected = RGBA(red: 0.5 + 0.2 * 1.402, green: 0.5 - 0.2 * 0.714136, blue: 0.5)
        #expect(YUVA(y: 0.5, u: 0.5, v: 0.7).rgba.isClose(to: expected))
    }

    @Test("U moves green and blue only")
    func blueDifference() {
        let expected = RGBA(red: 0.5, green: 0.5 - 0.2 * 0.344136, blue: 0.5 + 0.2 * 1.772)
        #expect(YUVA(y: 0.5, u: 0.7, v: 0.5).rgba.isClose(to: expected))
    }
}
