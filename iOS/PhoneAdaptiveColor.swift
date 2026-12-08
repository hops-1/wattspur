import SwiftUI
import UIKit
import WattspurMap

// The one place of the iPhone that turns a light/dark pair of hex values into a SwiftUI colour (B-187).
// The Mac has its twin in `App/AdaptiveColor.swift`; Shared/ may not use AppKit or UIKit (rule 6).
extension Color {
    /// A colour that is `light` or `dark` (0xRRGGBB, sRGB) with the appearance.
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// A colour of the maps' palette (B-226), for the light or dark appearance.
    static func map(_ pair: MapPalette.Pair) -> Color { .adaptive(light: pair.light, dark: pair.dark) }
}
