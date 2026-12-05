//
//  GreetingLibrary.swift
//  PregnancyDesk
//
//  问候语选取（需求文档 7.1）：早晨/中午/晚上各 10 条，
//  同一天内固定不变，跨天自动刷新。
//
//  选取方式为"日期序号 + 时段偏移"取模，纯函数，便于测试；
//  同一天同时段必然返回同一条，不同天必定推进到下一条。
//

import Foundation

enum GreetingLibrary {

    static func greeting(for date: Date) -> String {
        let part = DateUtils.DayPart.of(date)
        let list = greetings(for: part)
        guard !list.isEmpty else { return "" }
        let index = abs(dayOrdinal(for: date) + offset(for: part)) % list.count
        return list[index]
    }

    /// 时段标题：早上好 / 中午好 / 晚上好。
    static func title(for date: Date) -> String {
        DateUtils.DayPart.of(date).title
    }

    static func greetings(for part: DateUtils.DayPart) -> [String] {
        switch part {
        case .morning: return Strings.Greeting.morning
        case .noon: return Strings.Greeting.noon
        case .evening: return Strings.Greeting.evening
        }
    }

    /// 同一自然日的稳定序号（自公元纪年起算的天数）。
    private static func dayOrdinal(for date: Date) -> Int {
        DateUtils.calendar.ordinality(of: .day, in: .era, for: date) ?? 0
    }

    /// 三个时段使用不同偏移，避免同一句在一天内被复用。
    private static func offset(for part: DateUtils.DayPart) -> Int {
        switch part {
        case .morning: return 0
        case .noon: return 3
        case .evening: return 7
        }
    }
}
