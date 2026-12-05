//
//  DateUtils.swift
//  PregnancyDesk
//
//  日期归一化与展示。需求文档 3.3：所有日期按设备本地时区、自然日计算，
//  跨天判定点为本地时间 00:00，不做多时区换算。
//

import Foundation

enum DateUtils {

    /// 统一日历：公历、本地时区、周一为每周首日（仅影响展示，不影响孕周计算）。
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        calendar.locale = Locale(identifier: "zh_CN")
        calendar.firstWeekday = 2
        return calendar
    }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func startOfMonth(_ date: Date) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: components) ?? startOfDay(date)
    }

    /// 自然日差值：end 与 start 之间相差几个自然日，忽略时分秒。
    static func daysBetween(_ start: Date, _ end: Date) -> Int {
        let from = startOfDay(start)
        let to = startOfDay(end)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    static func adding(days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }

    /// 当天零点的稳定字符串键，用作 SwiftData 唯一约束与查询条件。
    static func dayKey(for date: Date) -> String {
        dayKeyFormatter.string(from: date)
    }

    static func date(fromDayKey key: String) -> Date? {
        guard let date = dayKeyFormatter.date(from: key) else { return nil }
        return startOfDay(date)
    }

    /// 月份键，用于"本月已花"的归集。
    static func monthKey(for date: Date) -> String {
        monthKeyFormatter.string(from: date)
    }

    static func isSameDay(_ lhs: Date, _ rhs: Date) -> Bool {
        calendar.isDate(lhs, inSameDayAs: rhs)
    }

    // MARK: - 展示

    enum Text {
        /// 12月16日
        static func monthDay(_ date: Date) -> String {
            monthDayFormatter.string(from: date)
        }

        /// 周三
        static func weekday(_ date: Date) -> String {
            weekdayFormatter.string(from: date)
        }

        /// 12月16日 周三
        static func monthDayWeekday(_ date: Date) -> String {
            "\(monthDay(date)) \(weekday(date))"
        }

        /// 2026年12月16日
        static func yearMonthDay(_ date: Date) -> String {
            yearMonthDayFormatter.string(from: date)
        }

        /// 12月
        static func month(_ date: Date) -> String {
            monthFormatter.string(from: date)
        }

        /// 2026年12月
        static func yearMonth(_ date: Date) -> String {
            yearMonthFormatter.string(from: date)
        }

        /// 首页问候区第二行的日期：12月6日 周日
        static func headerDate(_ date: Date) -> String {
            monthDayWeekday(date)
        }
    }

    /// 问候语时段：5:00–11:00 早晨，11:00–17:00 中午，其余为晚上。
    enum DayPart: Int {
        case morning = 0
        case noon = 1
        case evening = 2

        static func of(_ date: Date) -> DayPart {
            let hour = calendar.component(.hour, from: date)
            switch hour {
            case 5..<11: return .morning
            case 11..<17: return .noon
            default: return .evening
            }
        }

        var title: String {
            switch self {
            case .morning: return Strings.Home.greetingMorning
            case .noon: return Strings.Home.greetingNoon
            case .evening: return Strings.Home.greetingEvening
            }
        }
    }

    // MARK: - 格式化器

    private static let dayKeyFormatter = makeFormatter("yyyy-MM-dd")
    private static let monthKeyFormatter = makeFormatter("yyyy-MM")
    private static let monthDayFormatter = makeFormatter("M月d日")
    private static let weekdayFormatter = makeFormatter("EEE")
    private static let yearMonthDayFormatter = makeFormatter("yyyy年M月d日")
    private static let monthFormatter = makeFormatter("M月")
    private static let yearMonthFormatter = makeFormatter("yyyy年M月")

    private static func makeFormatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.timeZone = TimeZone.current
        formatter.calendar = calendar
        formatter.dateFormat = format
        return formatter
    }
}
