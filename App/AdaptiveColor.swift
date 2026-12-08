import AppKit
import SwiftUI
import WattspurMap

// The one place of the Mac that turns a light/dark pair of hex values into a SwiftUI colour (B-187).
// The iPhone has its twin in `iOS/PhoneAdaptiveColor.swift`; Shared/ may not use AppKit or UIKit (rule 6).
extension Color {
    /// A colour that is `light` or `dark` (0xRRGGBB, sRGB) with the appearance.
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let hex = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// A colour of the maps' palette (B-186), for the light or dark appearance.
    static func map(_ pair: MapPalette.Pair) -> Color { .adaptive(light: pair.light, dark: pair.dark) }
}
