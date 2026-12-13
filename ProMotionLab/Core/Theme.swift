import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}

enum Theme {
    // 背景与卡片
    static let background   = Color(hex: 0x000000)
    static let card         = Color(hex: 0x151518)
    static let cardElevated = Color(hex: 0x1C1C20)
    static let hairline     = Color(hex: 0x2A2A2F)

    // 文字
    static let textPrimary   = Color(hex: 0xF2F2F5)
    static let textSecondary = Color(hex: 0x8E8E93)
    static let textTertiary  = Color(hex: 0x5C5C63)

    // 强调色
    static let accent     = Color(hex: 0xA96BF5)
    static let accentDeep = Color(hex: 0x8B4DE8)
    static let lightning  = Color(hex: 0xFFD60A)

    // 图标底色 / 图标色
    static let tilePurpleBG = Color(hex: 0x3B2A66)
    static let tilePurpleFG = Color(hex: 0xC9A9FF)
    static let tileTealBG   = Color(hex: 0x14413C)
    static let tileTealFG   = Color(hex: 0x5FE3CE)
    static let tileGreenBG  = Color(hex: 0x1B3A22)
    static let tileGreenFG  = Color(hex: 0x76E08A)
    static let tileBlueBG   = Color(hex: 0x1B3550)
    static let tileBlueFG   = Color(hex: 0x5AC8FA)

    static let applyGradient = LinearGradient(
        colors: [Color(hex: 0xB27CF8), Color(hex: 0x9A5CF0)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func number(_ value: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}
