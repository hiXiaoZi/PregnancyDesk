//
//  PregnancyCalculatorTests.swift
//  PregnancyDeskTests
//
//  覆盖需求文档 3.2 的孕周、预产期互推、剩余天数与 45 周上限。
//

import XCTest
@testable import PregnancyDesk

final class PregnancyCalculatorTests: XCTestCase {

    func testGestationalAgeOnExactWeekBoundary() {
        let lmp = TestDate.day(2026, 3, 1)
        let today = TestDate.day(2026, 5, 10)   // 70 天
        let age = PregnancyCalculator.gestationalAge(lmp: lmp, today: today)

        XCTAssertEqual(age.weeks, 10)
        XCTAssertEqual(age.days, 0)
        XCTAssertEqual(age.label, "孕 10 周")
    }

    func testGestationalAgeWithRemainderDays() {
        let lmp = TestDate.day(2026, 3, 1)
        let today = TestDate.day(2026, 5, 13)   // 73 天
        let age = PregnancyCalculator.gestationalAge(lmp: lmp, today: today)

        XCTAssertEqual(age.weeks, 10)
        XCTAssertEqual(age.days, 3)
        XCTAssertEqual(age.totalDays, 73)
        XCTAssertEqual(age.label, "孕 10 周 + 3 天")
    }

    func testGestationalAgeIgnoresTimeOfDay() {
        let lmp = TestDate.day(2026, 3, 1)
        var evening = DateComponents()
        evening.year = 2026
        evening.month = 5
        evening.day = 13
        evening.hour = 23
        let today = DateUtils.calendar.date(from: evening)!

        XCTAssertEqual(PregnancyCalculator.gestationalAge(lmp: lmp, today: today).days, 3)
    }

    func testGestationalAgeWithFutureLMPReturnsZero() {
        let lmp = TestDate.day(2026, 5, 1)
        let today = TestDate.day(2026, 4, 1)
        XCTAssertEqual(PregnancyCalculator.gestationalAge(lmp: lmp, today: today), .zero)
    }

    func testEDDIs280DaysAfterLMP() {
        let lmp = TestDate.day(2026, 3, 1)
        let edd = PregnancyCalculator.edd(fromLMP: lmp)

        XCTAssertEqual(DateUtils.daysBetween(lmp, edd), 280)
    }

    func testLMPFromEDDIsInverse() {
        let edd = TestDate.day(2026, 12, 6)
        let lmp = PregnancyCalculator.lmp(fromEDD: edd)

        XCTAssertEqual(DateUtils.daysBetween(lmp, edd), 280)
        XCTAssertEqual(PregnancyCalculator.edd(fromLMP: lmp), DateUtils.startOfDay(edd))
    }

    func testFullTermIs40Weeks() {
        let lmp = TestDate.day(2026, 3, 1)
        let edd = PregnancyCalculator.edd(fromLMP: lmp)
        let age = PregnancyCalculator.gestationalAge(lmp: lmp, today: edd)

        XCTAssertEqual(age.weeks, 40)
        XCTAssertEqual(age.days, 0)
    }

    func testDaysRemainingPositive() {
        let edd = TestDate.day(2026, 12, 31)
        let today = TestDate.day(2026, 12, 6)

        XCTAssertEqual(PregnancyCalculator.daysRemaining(edd: edd, today: today), 25)
        XCTAssertEqual(
            PregnancyCalculator.remainingText(daysRemaining: 25),
            Strings.Gestation.remaining(days: 25)
        )
    }

    func testDaysRemainingNegativeShowsOverdue() {
        let edd = TestDate.day(2026, 12, 1)
        let today = TestDate.day(2026, 12, 4)
        let remaining = PregnancyCalculator.daysRemaining(edd: edd, today: today)

        XCTAssertEqual(remaining, -3)
        XCTAssertEqual(
            PregnancyCalculator.remainingText(daysRemaining: remaining),
            Strings.Gestation.overdue(days: 3)
        )
    }

    func testOver45WeeksFlag() {
        XCTAssertFalse(PregnancyCalculator.isOverReasonableWeeks(45))
        XCTAssertTrue(PregnancyCalculator.isOverReasonableWeeks(46))
    }

    func testFractionalWeekForChartAxis() {
        let lmp = TestDate.day(2026, 3, 1)
        let date = TestDate.day(2026, 3, 11)   // 10 天

        XCTAssertEqual(PregnancyCalculator.fractionalWeek(on: date, lmp: lmp), 10.0 / 7.0, accuracy: 0.0001)
    }

    func testDateOfWeekUsesWeekStart() {
        let lmp = TestDate.day(2026, 3, 1)
        let week12 = PregnancyCalculator.date(ofWeek: 12, lmp: lmp)

        XCTAssertEqual(DateUtils.daysBetween(lmp, week12), 84)
    }
}
