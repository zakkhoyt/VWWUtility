//
// KelvinTests.swift
//

import ColorUtilities
import CoreGraphics
import Testing

@Suite("Color temperature")
struct KelvinTests {
    @Test("Both types agree inside the supported range", arguments: stride(from: 1200.0, through: 12000, by: 400).map { CGFloat($0) })
    func typesAgree(degrees: CGFloat) {
        #expect(Kelvin(degrees: degrees).rgba.isClose(to: KKelvin(degrees: degrees).rgba))
    }

    @Test("Higher temperatures are bluer")
    func warmToCool() {
        let blues = [2000, 5000, 8000].map { Kelvin(degrees: $0).rgba.blue }
        #expect(blues == blues.sorted())
        #expect(blues[0] < blues[1] && blues[1] < blues[2])
    }

    @Test("KKelvin clamps to the supported range")
    func clamping() {
        #expect(KKelvin(degrees: 500).degrees == 1200)
        #expect(KKelvin(degrees: 20000).degrees == 12000)
    }
}
