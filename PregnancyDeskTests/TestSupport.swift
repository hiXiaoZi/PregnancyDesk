//
//  TestSupport.swift
//  PregnancyDeskTests
//
//  测试用日期构造。统一使用 DateUtils.calendar，保证与被测代码同一时区与日历。
//

import Foundation
@testable import PregnancyDesk

enum TestDate {

    /// 构造当天中午的时间，避开零点与夏令时的边界影响。
    static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        guard let date = DateUtils.calendar.date(from: components) else {
            fatalError("无法构造测试日期 \(year)-\(month)-\(day)")
        }
        return date
    }
}
