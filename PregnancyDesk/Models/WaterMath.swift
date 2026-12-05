//
//  WaterMath.swift
//  PregnancyDesk
//
//  喝水累计与目标的取值范围（需求文档 7.5）：
//  目标 500–4000ml，每次 ＋200，手动输入总量，累计不低于 0。
//

import Foundation

enum WaterMath {

    static let step = 200
    static let goalRange: ClosedRange<Int> = 500...4000
    static let intakeUpperBound = 4000

    static func clampedGoal(_ value: Int) -> Int {
        min(max(value, goalRange.lowerBound), goalRange.upperBound)
    }

    /// 累加或扣减，结果不落到负数，也不超过输入上限。
    static func adjust(_ current: Int, by delta: Int) -> Int {
        min(max(current + delta, 0), intakeUpperBound)
    }

    /// 进度条比例，达标后固定为 1。
    static func progress(done: Int, goal: Int) -> Double {
        guard goal > 0 else { return 0 }
        return min(max(Double(done) / Double(goal), 0), 1)
    }

    static func isReached(done: Int, goal: Int) -> Bool {
        goal > 0 && done >= goal
    }
}
