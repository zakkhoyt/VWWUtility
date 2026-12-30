//
// RGBA+TestGrid.swift
//

import ColorUtilities
import CoreGraphics

extension RGBA {
    /// Every combination of red, green and blue in steps of 0.1 (1,331 colors).
    static let testGrid: [RGBA] = {
        let steps = (0...10).map { CGFloat($0) / 10 }
        return steps.flatMap { red in
            steps.flatMap { green in
                steps.map { blue in RGBA(red: red, green: green, blue: blue) }
            }
        }
    }()

    /// Whether every component is within `tolerance` of the matching component in `other`.
    func isClose(to other: RGBA, tolerance: CGFloat = 0.0001) -> Bool {
        abs(red - other.red) <= tolerance
            && abs(green - other.green) <= tolerance
            && abs(blue - other.blue) <= tolerance
            && abs(alpha - other.alpha) <= tolerance
    }
}
