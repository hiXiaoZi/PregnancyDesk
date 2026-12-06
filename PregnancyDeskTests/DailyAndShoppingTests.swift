//
//  DailyAndShoppingTests.swift
//  PregnancyDeskTests
//
//  覆盖喝水累计与目标区间、购物预算归集、数字输入过滤。
//

import XCTest
@testable import PregnancyDesk

final class WaterMathTests: XCTestCase {

    func testAdjustByStep() {
        XCTAssertEqual(WaterMath.adjust(0, by: WaterMath.step), 200)
        XCTAssertEqual(WaterMath.adjust(1650, by: WaterMath.step), 1850)
    }

    func testAdjustNeverGoesNegative() {
        XCTAssertEqual(WaterMath.adjust(100, by: -WaterMath.step), 0)
    }

    func testAdjustCapsAtUpperBound() {
        XCTAssertEqual(WaterMath.adjust(4000, by: WaterMath.step), WaterMath.intakeUpperBound)
    }

    func testGoalClamping() {
        XCTAssertEqual(WaterMath.clampedGoal(0), 500)
        XCTAssertEqual(WaterMath.clampedGoal(1700), 1700)
        XCTAssertEqual(WaterMath.clampedGoal(9999), 4000)
    }

    func testProgressClampedToOne() {
        XCTAssertEqual(WaterMath.progress(done: 850, goal: 1700), 0.5, accuracy: 0.0001)
        XCTAssertEqual(WaterMath.progress(done: 2000, goal: 1700), 1)
        XCTAssertEqual(WaterMath.progress(done: 0, goal: 1700), 0)
    }

    func testReachedFlag() {
        XCTAssertTrue(WaterMath.isReached(done: 1700, goal: 1700))
        XCTAssertFalse(WaterMath.isReached(done: 1699, goal: 1700))
        XCTAssertFalse(WaterMath.isReached(done: 100, goal: 0))
    }
}

final class ShoppingMathTests: XCTestCase {

    private func entry(_ amount: Int, bought: Bool, boughtAt: Date?, createdAt: Date) -> ShoppingSpendEntry {
        ShoppingSpendEntry(amount: amount, isBought: bought, boughtAt: boughtAt, createdAt: createdAt)
    }

    func testSpentCountsOnlyBoughtItemsInCurrentMonth() {
        let month = TestDate.day(2026, 12, 6)
        let entries = [
            entry(199, bought: true, boughtAt: TestDate.day(2026, 12, 2), createdAt: TestDate.day(2026, 11, 20)),
            entry(300, bought: true, boughtAt: TestDate.day(2026, 11, 28), createdAt: TestDate.day(2026, 11, 20)),
            entry(500, bought: false, boughtAt: nil, createdAt: TestDate.day(2026, 12, 3))
        ]

        XCTAssertEqual(ShoppingMath.spentThisMonth(entries: entries, month: month), 199)
    }

    func testUnboughtItemFallsBackToCreatedMonthButIsExcluded() {
        let month = TestDate.day(2026, 12, 6)
        let entries = [entry(999, bought: false, boughtAt: nil, createdAt: TestDate.day(2026, 12, 1))]

        XCTAssertEqual(ShoppingMath.spentThisMonth(entries: entries, month: month), 0)
    }

    func testOverBudgetFlag() {
        XCTAssertTrue(ShoppingMath.isOverBudget(spent: 3001, budget: 3000))
        XCTAssertFalse(ShoppingMath.isOverBudget(spent: 3000, budget: 3000))
        XCTAssertFalse(ShoppingMath.isOverBudget(spent: 100, budget: 0))
    }

    func testProgressClamped() {
        XCTAssertEqual(ShoppingMath.progress(spent: 1500, budget: 3000), 0.5, accuracy: 0.0001)
        XCTAssertEqual(ShoppingMath.progress(spent: 6000, budget: 3000), 1)
        XCTAssertEqual(ShoppingMath.progress(spent: 100, budget: 0), 0)
    }

    func testNegativeAmountIsIgnored() {
        let month = TestDate.day(2026, 12, 6)
        let entries = [entry(-100, bought: true, boughtAt: TestDate.day(2026, 12, 2), createdAt: TestDate.day(2026, 12, 1))]

        XCTAssertEqual(ShoppingMath.spentThisMonth(entries: entries, month: month), 0)
    }
}

final class NumberInputTests: XCTestCase {

    func testLettersAndMinusAreDropped() {
        XCTAssertEqual(NumberInput.sanitize("ab-12c3", allowsDecimal: false), "123")
    }

    func testOnlyOneDecimalPoint() {
        // 默认只保留 1 位小数：第二个小数点连同其后数字被丢弃
        XCTAssertEqual(NumberInput.sanitize("36.7.5", allowsDecimal: true), "36.7")
        // 允许 2 位小数时，第二个小数点被忽略而不是截断后面内容
        XCTAssertEqual(NumberInput.sanitize("36.7.5", allowsDecimal: true, maxFractionDigits: 2), "36.75")
    }

    func testFractionDigitsLimited() {
        XCTAssertEqual(NumberInput.sanitize("36.789", allowsDecimal: true, maxFractionDigits: 1), "36.7")
    }

    func testDecimalPointRequiresLeadingDigit() {
        XCTAssertEqual(NumberInput.sanitize(".5", allowsDecimal: true), "5")
    }

    func testIntegerUpperBound() {
        XCTAssertEqual(NumberInput.integer(from: "9999", upperBound: 4000), 4000)
        XCTAssertNil(NumberInput.integer(from: "abc", upperBound: 4000))
    }
}
