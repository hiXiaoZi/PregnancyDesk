//
//  GreetingLibraryTests.swift
//  PregnancyDeskTests
//
//  覆盖需求文档 7.1：同一天内不重复变化，跨天自动刷新，
//  且三个时段各 10 条、共 30 条。
//

import XCTest
@testable import PregnancyDesk

final class GreetingLibraryTests: XCTestCase {

    func testGreetingCounts() {
        XCTAssertEqual(Strings.Greeting.morning.count, 10)
        XCTAssertEqual(Strings.Greeting.noon.count, 10)
        XCTAssertEqual(Strings.Greeting.evening.count, 10)
        XCTAssertEqual(
            Strings.Greeting.morning.count + Strings.Greeting.noon.count + Strings.Greeting.evening.count,
            30
        )
    }

    func testSameDayIsStable() {
        // 必须在同一时段内比较：不同时段的问候语取自不同列表，本就不同。
        let calendar = DateUtils.calendar
        func date(hour: Int) -> Date {
            var components = DateComponents()
            components.year = 2026
            components.month = 12
            components.day = 6
            components.hour = hour
            return calendar.date(from: components)!
        }

        XCTAssertEqual(
            GreetingLibrary.greeting(for: date(hour: 6)),
            GreetingLibrary.greeting(for: date(hour: 10)),
            "同一天同一时段的问候语应保持一致"
        )
        XCTAssertEqual(
            GreetingLibrary.greeting(for: date(hour: 12)),
            GreetingLibrary.greeting(for: date(hour: 16)),
            "中午时段同样应在一天内稳定"
        )
    }

    func testNextDayChanges() {
        let day1 = TestDate.day(2026, 12, 6)
        let day2 = TestDate.day(2026, 12, 7)

        XCTAssertNotEqual(
            GreetingLibrary.greeting(for: day1),
            GreetingLibrary.greeting(for: day2)
        )
    }

    func testGreetingComesFromCorrectSlot() {
        var morning = DateComponents()
        morning.year = 2026
        morning.month = 12
        morning.day = 6
        morning.hour = 7

        var noon = morning
        noon.hour = 13

        var evening = morning
        evening.hour = 21

        let calendar = DateUtils.calendar
        XCTAssertTrue(Strings.Greeting.morning.contains(GreetingLibrary.greeting(for: calendar.date(from: morning)!)))
        XCTAssertTrue(Strings.Greeting.noon.contains(GreetingLibrary.greeting(for: calendar.date(from: noon)!)))
        XCTAssertTrue(Strings.Greeting.evening.contains(GreetingLibrary.greeting(for: calendar.date(from: evening)!)))
    }

    func testDayPartBoundaries() {
        let calendar = DateUtils.calendar
        func date(hour: Int) -> Date {
            var components = DateComponents()
            components.year = 2026
            components.month = 12
            components.day = 6
            components.hour = hour
            return calendar.date(from: components)!
        }

        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 5)), .morning)
        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 10)), .morning)
        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 11)), .noon)
        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 16)), .noon)
        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 17)), .evening)
        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 23)), .evening)
        XCTAssertEqual(DateUtils.DayPart.of(date(hour: 2)), .evening)
    }
}
