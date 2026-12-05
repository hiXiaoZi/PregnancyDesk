//
//  DesignToken.swift
//  PregnancyDesk
//
//  颜色、字号、间距、圆角、阴影的唯一来源（需求文档 5.1 / 5.2 / 13）。
//  任何视图里不允许出现散落的色值与字号硬编码。
//

import SwiftUI

// MARK: - 颜色

extension UIColor {
    convenience init(hex: UInt32, opacity: CGFloat = 1) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: opacity)
    }
}

extension Color {
    /// 同时给出浅色与深色两套色值，跟随系统外观自动切换（NFR-06）。
    init(light: UInt32, dark: UInt32, lightOpacity: CGFloat = 1, darkOpacity: CGFloat = 1) {
        self.init(uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(hex: dark, opacity: darkOpacity)
            }
            return UIColor(hex: light, opacity: lightOpacity)
        })
    }
}

enum Palette {
    /// 页面背景 #FAF7F2 / 深色 #1C1A19
    static let background = Color(light: 0xFAF7F2, dark: 0x1C1A19)
    /// 卡片底 #FFFFFF 92% / 深色 #2A2726
    static let card = Color(light: 0xFFFFFF, dark: 0x2A2726, lightOpacity: 0.92)
    /// 卡片内嵌的次级底色，用于标签组与输入框
    static let inset = Color(light: 0xF7F2EB, dark: 0x353130)
    /// 主文字 #3D3A3A，深色反白
    static let primaryText = Color(light: 0x3D3A3A, dark: 0xF4F0EC)
    /// 辅助文字 #8A8580
    static let secondaryText = Color(light: 0x8A8580, dark: 0xA9A29B)
    /// 分割线 #EFEAE3
    static let divider = Color(light: 0xEFEAE3, dark: 0x3B3735)
    /// 警示 #F2C078
    static let warning = Color(light: 0xF2C078, dark: 0xF2C078)
    /// 已完成灰底
    static let doneFill = Color(light: 0xEFEAE3, dark: 0x3B3735)

    /// 淡粉、浅紫、暖橘的固定色值（需要单独引用时使用，例如状态描边）。
    static let pink = Color(hex: 0xF7C7CE)
    static let lavender = Color(hex: 0xD9CDEF)
    static let orange = Color(hex: 0xF8D3B8)
}

// MARK: - 尺寸

enum Layout {
    static let cardCorner: CGFloat = 20
    static let cardSpacing: CGFloat = 16
    static let pagePadding: CGFloat = 20
    static let cardPadding: CGFloat = 16
    static let headerHeight: CGFloat = 180
    static let avatarSize: CGFloat = 48
    static let minimumTap: CGFloat = 44

    /// 卡片阴影：y=4，blur=12，黑 6%
    static let cardShadowColor = Color.black.opacity(0.06)
    static let cardShadowRadius: CGFloat = 12
    static let cardShadowY: CGFloat = 4
}

// MARK: - 字号

enum Typography {

    enum Role: CaseIterable {
        case largeTitle   // 28 Semibold
        case cardTitle    // 20 Semibold
        case body         // 15 Regular
        case caption      // 13 Regular
    }

    /// 统一使用系统字体 PingFang SC，并通过 `relativeTo` 支持动态字体（NFR-07）。
    static func font(_ role: Role) -> Font {
        let size: CGFloat
        let weight: Font.Weight
        let relative: Font.TextStyle

        switch role {
        case .largeTitle:
            size = 28
            weight = .semibold
            relative = .title
        case .cardTitle:
            size = 20
            weight = .semibold
            relative = .title3
        case .body:
            size = 15
            weight = .regular
            relative = .body
        case .caption:
            size = 13
            weight = .regular
            relative = .footnote
        }

        return .custom("PingFang SC", size: size, relativeTo: relative).weight(weight)
    }

    /// 数字需要等宽，避免倒计时与数值跳动时左右抖动。
    static func number(_ role: Role) -> Font {
        font(role).monospacedDigit()
    }
}

// MARK: - 通用卡片修饰

struct CardSurface: ViewModifier {
    var padding: CGFloat = Layout.cardPadding

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Layout.cardCorner, style: .continuous))
            .shadow(
                color: Layout.cardShadowColor,
                radius: Layout.cardShadowRadius,
                x: 0,
                y: Layout.cardShadowY
            )
    }
}

extension View {
    /// 首页与各页统一的卡片外观。
    func cardSurface(padding: CGFloat = Layout.cardPadding) -> some View {
        modifier(CardSurface(padding: padding))
    }
}
