//
//  PregnancyColorScale.swift
//  PregnancyDesk
//
//  孕周过渡色。顶部渐变、进度环与每日卡片共用同一套刻度，
//  保证孕早/中/晚三段的色彩过渡在全局一致。
//  色板来源：需求文档 5.1「主色随孕周线性过渡：孕早期偏浅紫 → 孕中期淡粉 → 孕晚期暖橘」。
//

import SwiftUI

extension Color {
    /// 用 0xRRGGBB 形式的整数构造颜色。
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

/// 三锚点线性插值：0 周浅紫 → 20 周淡粉 → 40 周暖橘。
enum PregnancyAccent {

    struct Components: Equatable {
        let red: Double
        let green: Double
        let blue: Double

        init(hex: UInt32) {
            red = Double((hex >> 16) & 0xFF) / 255.0
            green = Double((hex >> 8) & 0xFF) / 255.0
            blue = Double(hex & 0xFF) / 255.0
        }

        init(red: Double, green: Double, blue: Double) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        var color: Color {
            Color(.sRGB, red: red, green: green, blue: blue, opacity: 1)
        }

        /// 线性混合，t 为 0 时取 self，为 1 时取 other。
        func blended(with other: Components, t: Double) -> Components {
            let clamped = min(max(t, 0), 1)
            return Components(
                red: red + (other.red - red) * clamped,
                green: green + (other.green - green) * clamped,
                blue: blue + (other.blue - blue) * clamped
            )
        }
    }

    /// 孕早期浅紫。
    static let early = Components(hex: 0xD9CDEF)
    /// 孕中期淡粉。
    static let middle = Components(hex: 0xF7C7CE)
    /// 孕晚期暖橘。
    static let late = Components(hex: 0xF8D3B8)

    /// 以 40 周为终点把孕周映射到 0…1；超过 40 周固定为 1，不继续变深。
    static func progress(weeks: Int, days: Int = 0) -> Double {
        let totalWeeks = Double(max(weeks, 0)) + Double(min(max(days, 0), 6)) / 7.0
        return min(max(totalWeeks / 40.0, 0), 1)
    }

    static func components(weeks: Int, days: Int = 0) -> Components {
        let value = progress(weeks: weeks, days: days)
        if value <= 0.5 {
            return early.blended(with: middle, t: value / 0.5)
        }
        return middle.blended(with: late, t: (value - 0.5) / 0.5)
    }

    static func color(weeks: Int, days: Int = 0) -> Color {
        components(weeks: weeks, days: days).color
    }

    /// 顶部问候区的渐变：主色到主色的浅化版本，避免大面积纯色。
    static func headerGradient(weeks: Int, days: Int = 0) -> LinearGradient {
        let base = components(weeks: weeks, days: days)
        let top = base.blended(with: Components(hex: 0xFFFFFF), t: 0.28)
        let bottom = base.blended(with: Components(hex: 0xFFFFFF), t: 0.02)
        return LinearGradient(
            colors: [top.color, bottom.color],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
