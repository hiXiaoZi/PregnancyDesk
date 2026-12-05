//
//  CheckStatusTests.swift
//  PregnancyDeskTests
//
//  覆盖需求文档 7.2 的三态判定与首页取数规则。
//

import XCTest
@testable import PregnancyDesk

final class CheckStatusTests: XCTestCase {

    private func makeItem(
        name: String = "检查",
        suggested: Date,
        isDone: Bool = false,
        isOptional: Bool = false,
        isEnabled: Bool = true,
        weekStart: Int = 10,
        weekEnd: Int = 12,
        sortIndex: Int = 0
    ) -> CheckItem {
        let item = CheckItem(
            planKey: "",
            name: name,
            weeksLabel: "\(weekStart)–\(weekEnd) 周",
            weekStart: weekStart,
            weekEnd: weekEnd,
            suggestedDate: suggested,
            isOptional: isOptional,
            isEnabled: isEnabled,
            sortIndex: sortIndex
        )
        item.isDone = isDone
        return item
    }

    // MARK: - 三态

    func testDoneWinsOverDate() {
        let today = TestDate.day(2026, 12, 6)
        let status = CheckStatusEvaluator.status(
            isDone: true,
            suggestedDate: TestDate.day(2026, 1, 1),
            today: today
        )
        XCTAssertEqual(status, .done)
        XCTAssertEqual(status.title, Strings.Check.statusDone)
    }

    func testSuggestedTodayIsPending() {
        let today = TestDate.day(2026, 12, 6)
        XCTAssertEqual(
            CheckStatusEvaluator.status(isDone: false, suggestedDate: today, today: today),
            .pending
        )
    }

    func testSuggestedTomorrowIsPending() {
        let today = TestDate.day(2026, 12, 6)
        XCTAssertEqual(
            CheckStatusEvaluator.status(
                isDone: false,
                suggestedDate: DateUtils.adding(days: 1, to: today),
                today: today
            ),
            .pending
        )
    }

    func testSuggestedYesterdayIsMissed() {
        let today = TestDate.day(2026, 12, 6)
        XCTAssertEqual(
            CheckStatusEvaluator.status(
                isDone: false,
                suggestedDate: DateUtils.adding(days: -1, to: today),
                today: today
            ),
            .missed
        )
    }

    // MARK: - 首页取数

    func testItemsThisWeekFiltersByWeekRange() {
        let today = TestDate.day(2026, 12, 6)
        let inRange = makeItem(name: "本周", suggested: today, weekStart: 10, weekEnd: 12)
        let outOfRange = makeItem(name: "下周", suggested: today, weekStart: 20, weekEnd: 24)

        let items = CheckPlanner.itemsThisWeek([inRange, outOfRange], weeks: 11)
        XCTAssertEqual(items.map(\.name), ["本周"])
    }

    func testHiddenOptionalItemIsNotVisible() {
        let today = TestDate.day(2026, 12, 6)
        let hidden = makeItem(suggested: today, isOptional: true, isEnabled: false, weekStart: 10, weekEnd: 12)

        XCTAssertFalse(hidden.isVisibleInPlan)
        XCTAssertTrue(CheckPlanner.itemsThisWeek([hidden], weeks: 11).isEmpty)
    }

    func testDoneOptionalItemStaysVisibleAfterDisabling() {
        let today = TestDate.day(2026, 12, 6)
        let item = makeItem(suggested: today, isDone: true, isOptional: true, isEnabled: false)

        XCTAssertTrue(item.isVisibleInPlan)
    }

    func testNextUpcomingSkipsDoneAndPast() {
        let today = TestDate.day(2026, 12, 6)
        let past = makeItem(name: "已错过", suggested: DateUtils.adding(days: -10, to: today))
        let done = makeItem(name: "已完成", suggested: DateUtils.adding(days: 2, to: today), isDone: true)
        let next = makeItem(name: "下一次", suggested: DateUtils.adding(days: 5, to: today))
        let later = makeItem(name: "更晚", suggested: DateUtils.adding(days: 20, to: today))

        let result = CheckPlanner.nextUpcoming([past, done, next, later], today: today)
        XCTAssertEqual(result?.name, "下一次")
    }

    func testNextUpcomingReturnsNilWhenNothingLeft() {
        let today = TestDate.day(2026, 12, 6)
        let past = makeItem(suggested: DateUtils.adding(days: -1, to: today))

        XCTAssertNil(CheckPlanner.nextUpcoming([past], today: today))
    }

    func testNearestPendingPicksClosestByAbsenceDays() {
        let today = TestDate.day(2026, 12, 6)
        let far = makeItem(name: "很远", suggested: DateUtils.adding(days: 40, to: today))
        let near = makeItem(name: "很近", suggested: DateUtils.adding(days: -3, to: today))

        XCTAssertEqual(CheckPlanner.nearestPending([far, near], today: today)?.name, "很近")
    }

    func testCardItemsFallBackToNearestPending() {
        let today = TestDate.day(2026, 12, 6)
        let item = makeItem(name: "退路", suggested: today, weekStart: 30, weekEnd: 32)

        let items = CheckPlanner.cardItems([item], weeks: 11, today: today)
        XCTAssertEqual(items.first?.name, "退路")
    }

    // MARK: - 计划清单

    func testRequiredPlanHasTenGroups() {
        XCTAssertEqual(CheckPlanCatalog.required.count, 10)
        XCTAssertEqual(CheckPlanCatalog.optional.count, 6)
    }

    func testRequiredItemsAreNotDeletable() {
        let item = makeItem(suggested: TestDate.day(2026, 12, 6), isOptional: false)
        XCTAssertFalse(item.isDeletable)
    }

    func testSuggestedDateFollowsWeekStart() {
        let lmp = TestDate.day(2026, 3, 1)
        let definition = CheckPlanCatalog.required[2]   // NT 检查 11–13 周
        let date = CheckPlanCatalog.suggestedDate(for: definition, lmp: lmp)

        XCTAssertEqual(DateUtils.daysBetween(lmp, date), 11 * 7)
    }
}
