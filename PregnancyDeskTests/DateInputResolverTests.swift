//
//  DateInputResolverTests.swift
//  PregnancyDeskTests
//
//  覆盖需求文档 3.2 的五条日期规则：
//  单填互推、双填以最后修改为准、偏差超 7 天提示、末次月经不能晚于今天、两者都空拒绝。
//

import XCTest
@testable import PregnancyDesk

final class DateInputResolverTests: XCTestCase {

    func testBothEmptyThrows() {
        XCTAssertThrowsError(
            try DateInputResolver.resolve(lmp: nil, edd: nil, lastEdited: .lmp, today: TestDate.day(2026, 12, 6))
        ) { error in
            XCTAssertEqual(error as? DateInputError, .empty)
        }
    }

    func testLMPOnlyDerivesEDD() throws {
        let lmp = TestDate.day(2026, 3, 1)
        let resolved = try DateInputResolver.resolve(
            lmp: lmp,
            edd: nil,
            lastEdited: .lmp,
            today: TestDate.day(2026, 12, 6)
        )

        XCTAssertEqual(DateUtils.daysBetween(resolved.lmp, resolved.edd), 280)
        XCTAssertFalse(resolved.didConflict)
    }

    func testEDDOnlyDerivesLMP() throws {
        let edd = TestDate.day(2027, 1, 5)
        let resolved = try DateInputResolver.resolve(
            lmp: nil,
            edd: edd,
            lastEdited: .edd,
            today: TestDate.day(2026, 12, 6)
        )

        XCTAssertEqual(DateUtils.daysBetween(resolved.lmp, resolved.edd), 280)
        XCTAssertFalse(resolved.didConflict)
    }

    func testConflictWithinToleranceIsSilent() throws {
        let lmp = TestDate.day(2026, 3, 1)
        let edd = TestDate.day(2026, 12, 10)   // 与 280 天相差 4 天

        let resolved = try DateInputResolver.resolve(
            lmp: lmp,
            edd: edd,
            lastEdited: .edd,
            today: TestDate.day(2026, 12, 6)
        )

        XCTAssertFalse(resolved.didConflict)
    }

    func testConflictBeyondToleranceFlags() throws {
        let lmp = TestDate.day(2026, 3, 1)
        let edd = TestDate.day(2027, 1, 15)   // 偏离 280 天超过 7 天

        let resolved = try DateInputResolver.resolve(
            lmp: lmp,
            edd: edd,
            lastEdited: .edd,
            today: TestDate.day(2026, 12, 6)
        )

        XCTAssertTrue(resolved.didConflict)
        XCTAssertEqual(DateUtils.daysBetween(resolved.lmp, resolved.edd), 280)
        XCTAssertEqual(resolved.edd, DateUtils.startOfDay(edd))
    }

    func testLastEditedLMPWins() throws {
        let lmp = TestDate.day(2026, 3, 1)
        let edd = TestDate.day(2027, 1, 15)

        let resolved = try DateInputResolver.resolve(
            lmp: lmp,
            edd: edd,
            lastEdited: .lmp,
            today: TestDate.day(2026, 12, 6)
        )

        XCTAssertEqual(resolved.lmp, DateUtils.startOfDay(lmp))
        XCTAssertEqual(DateUtils.daysBetween(resolved.lmp, resolved.edd), 280)
        XCTAssertTrue(resolved.didConflict)
    }

    func testFutureLMPIsRejected() {
        let lmp = TestDate.day(2026, 12, 10)
        let today = TestDate.day(2026, 12, 6)

        XCTAssertThrowsError(
            try DateInputResolver.resolve(lmp: lmp, edd: nil, lastEdited: .lmp, today: today)
        ) { error in
            XCTAssertEqual(error as? DateInputError, .lmpInFuture)
            XCTAssertEqual((error as? DateInputError)?.message, Strings.Gestation.lmpInFuture)
        }
    }

    func testTodayAsLMPIsAccepted() throws {
        let today = TestDate.day(2026, 12, 6)
        let resolved = try DateInputResolver.resolve(lmp: today, edd: nil, lastEdited: .lmp, today: today)

        XCTAssertEqual(resolved.lmp, DateUtils.startOfDay(today))
    }

    func testResultIsNormalizedToStartOfDay() throws {
        var components = DateComponents()
        components.year = 2026
        components.month = 3
        components.day = 1
        components.hour = 21
        let lmp = DateUtils.calendar.date(from: components)!

        let resolved = try DateInputResolver.resolve(
            lmp: lmp,
            edd: nil,
            lastEdited: .lmp,
            today: TestDate.day(2026, 12, 6)
        )

        XCTAssertEqual(resolved.lmp, DateUtils.startOfDay(lmp))
    }
}
