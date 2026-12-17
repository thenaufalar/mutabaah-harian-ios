import SwiftUI
import UIKit

public enum MutabaahPalette {
    public static let emeraldPrimary = Color(red: 0.059, green: 0.431, blue: 0.329) // #0F6E54
    public static let emeraldDark = Color(red: 0.039, green: 0.310, blue: 0.235)    // #0A4F3C
    public static let emeraldLight = Color(red: 0.102, green: 0.541, blue: 0.420)   // #1A8A6B
    public static let mintSoft = Color(red: 0.847, green: 0.953, blue: 0.910)       // #D8F3E8
    public static let goldAccent = Color(red: 0.784, green: 0.588, blue: 0.243)     // #C8963E
    public static let goldHighlight = Color(red: 0.965, green: 0.824, blue: 0.478)  // #F6D27A

    public static let alabasterBg = adaptive(
        light: UIColor(red: 0.965, green: 0.973, blue: 0.965, alpha: 1.0),
        dark: UIColor(red: 0.047, green: 0.082, blue: 0.071, alpha: 1.0)
    )

    public static let cardBg = adaptive(
        light: UIColor.white,
        dark: UIColor(red: 0.075, green: 0.125, blue: 0.106, alpha: 1.0)
    )

    public static let mutedSurface = adaptive(
        light: UIColor(red: 0.933, green: 0.953, blue: 0.941, alpha: 1.0),
        dark: UIColor(red: 0.106, green: 0.173, blue: 0.145, alpha: 1.0)
    )

    public static let doneContainer = adaptive(
        light: UIColor(red: 0.882, green: 0.965, blue: 0.925, alpha: 1.0),
        dark: UIColor(red: 0.071, green: 0.247, blue: 0.192, alpha: 1.0)
    )

    public static let doneText = adaptive(
        light: UIColor(red: 0.043, green: 0.337, blue: 0.255, alpha: 1.0),
        dark: UIColor(red: 0.741, green: 0.949, blue: 0.871, alpha: 1.0)
    )

    public static let outlineSoft = adaptive(
        light: UIColor(red: 0.851, green: 0.898, blue: 0.875, alpha: 1.0),
        dark: UIColor(red: 0.169, green: 0.255, blue: 0.220, alpha: 1.0)
    )

    public static let inkPrimary = adaptive(
        light: UIColor(red: 0.063, green: 0.145, blue: 0.114, alpha: 1.0),
        dark: UIColor(red: 0.898, green: 0.937, blue: 0.918, alpha: 1.0)
    )

    public static let inkMuted = adaptive(
        light: UIColor(red: 0.337, green: 0.420, blue: 0.384, alpha: 1.0),
        dark: UIColor(red: 0.624, green: 0.706, blue: 0.667, alpha: 1.0)
    )

    private static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }
}
