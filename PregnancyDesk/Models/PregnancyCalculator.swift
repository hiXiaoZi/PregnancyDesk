//
//  PregnancyCalculator.swift
//  PregnancyDesk
//
//  孕周与预产期的唯一计算入口（需求文档 3.1 / 3.2）。
//  纯函数、无状态，便于单元测试。
//

import Foundation

struct GestationalAge: Equatable {
    let weeks: Int
    let days: Int

    var totalDays: Int { weeks * 7 + days }

    /// 孕 10 周 + 5 天；孕天为 0 时显示 孕 10 周。
    var label: String { Strings.Gestation.label(weeks: weeks, days: days) }

    /// 小数孕周，用于图表横轴与颜色过渡（如 12 周 3 天 → 12.43）。
    var fractionalWeeks: Double {
        Double(weeks) + Double(days) / 7.0
    }

    static let zero = GestationalAge(weeks: 0, days: 0)
}

enum PregnancyCalculator {

    /// 标准孕期天数：LMP + 280 天 = EDD。
    static let standardGestationDays = 280

    /// 超过此孕周即提示核对日期，但不锁死功能（需求文档 3.2）。
    static let maxReasonableWeeks = 45

    /// 孕周 = floor(天数 / 7)，孕天 = 天数 mod 7，按自然日计算。
    /// LMP 晚于今天时返回 0，由上层阻止这种数据入库。
    static func gestationalAge(lmp: Date, today: Date) -> GestationalAge {
        let days = DateUtils.daysBetween(lmp, today)
        guard days > 0 else { return .zero }
        return GestationalAge(weeks: days / 7, days: days % 7)
    }

    static func edd(fromLMP lmp: Date) -> Date {
        DateUtils.adding(days: standardGestationDays, to: DateUtils.startOfDay(lmp))
    }

    static func lmp(fromEDD edd: Date) -> Date {
        DateUtils.adding(days: -standardGestationDays, to: DateUtils.startOfDay(edd))
    }

    /// EDD 减今天；负数表示已超预产期。
    static func daysRemaining(edd: Date, today: Date) -> Int {
        DateUtils.daysBetween(today, edd)
    }

    /// 剩余天数的展示文案。
    static func remainingText(daysRemaining: Int) -> String {
        daysRemaining >= 0
            ? Strings.Gestation.remaining(days: daysRemaining)
            : Strings.Gestation.overdue(days: abs(daysRemaining))
    }

    static func isOverReasonableWeeks(_ weeks: Int) -> Bool {
        weeks > maxReasonableWeeks
    }

    /// 第 N 周第一天的日期，用于按孕周排布检查计划与图表横轴。
    static func date(ofWeek week: Int, lmp: Date) -> Date {
        DateUtils.adding(days: week * 7, to: DateUtils.startOfDay(lmp))
    }

    /// 某天对应的小数孕周，用于统计页"横轴为孕周"的每日数据点。
    static func fractionalWeek(on date: Date, lmp: Date) -> Double {
        let days = DateUtils.daysBetween(lmp, date)
        guard days > 0 else { return 0 }
        return Double(days) / 7.0
    }
}
