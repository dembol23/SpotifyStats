import SwiftUI
import UIKit

@MainActor
enum DSColors {
    static let accent = Color(uiColor: accentUIColor)
    static let accentUIColor = UIColor(red: 30.0 / 255, green: 215.0 / 255, blue: 96.0 / 255, alpha: 1)
    static let onAccent = Color.black
    static let accentText = adaptive(light: 0x087533, dark: 0x1ED760)

    static let background = adaptive(light: 0xFFFFFF, dark: 0x121212)
    static let surface = adaptive(light: 0xF5F5F7, dark: 0x242424)
    static let surfaceElevated = adaptive(light: 0xE9E9ED, dark: 0x333333)
    static let border = Color(uiColor: .separator)
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let placeholder = adaptive(light: 0xDADAE0, dark: 0x383838)
    static let segmentedBackground = Color.gray.opacity(0.1)
    static let positive = accentText
    static let warning = adaptive(light: 0x875000, dark: 0xFFD166)
    static let negative = adaptive(light: 0xBA2525, dark: 0xFF6961)
    static let destructiveBackground = adaptive(light: 0xBA2525, dark: 0xFF6961)
    static let onDestructive = adaptive(light: 0xFFFFFF, dark: 0x181818)
    static let pressedTextUIColor = UIColor.white

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
