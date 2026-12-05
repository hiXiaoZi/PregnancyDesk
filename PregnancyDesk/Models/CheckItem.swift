//
//  CheckItem.swift
//  PregnancyDesk
//
//  产检项（需求文档 7.3 / 7.4 / 9）。
//  必做项不可删、建议孕周与建议日期只读；实际日期、完成状态、备注、照片可编辑。
//

import Foundation
import SwiftData

@Model
final class CheckItem {

    @Attribute(.unique) var uid: UUID
    /// 播种时的业务键，用于版本升级对齐；自定义项为空串。
    var planKey: String

    var name: String
    /// 清单左侧展示的孕周文案，如 "11–13 周 +6"。
    var weeksLabel: String
    var weekStart: Int
    var weekEnd: Int

    var suggestedDate: Date
    var actualDate: Date?
    var isDone: Bool

    var isOptional: Bool
    /// 加做项是否被用户勾选启用；必做项恒为 true。
    var isEnabled: Bool
    var isCustom: Bool

    var note: String
    var detail: String
    var sortIndex: Int

    init(
        uid: UUID = UUID(),
        planKey: String,
        name: String,
        weeksLabel: String,
        weekStart: Int,
        weekEnd: Int,
        suggestedDate: Date,
        isOptional: Bool,
        isEnabled: Bool,
        isCustom: Bool = false,
        sortIndex: Int,
        detail: String = ""
    ) {
        self.uid = uid
        self.planKey = planKey
        self.name = name
        self.weeksLabel = weeksLabel
        self.weekStart = weekStart
        self.weekEnd = weekEnd
        self.suggestedDate = DateUtils.startOfDay(suggestedDate)
        self.actualDate = nil
        self.isDone = false
        self.isOptional = isOptional
        self.isEnabled = isEnabled
        self.isCustom = isCustom
        self.note = ""
        self.detail = detail
        self.sortIndex = sortIndex
    }

    // MARK: 派生

    func status(on today: Date) -> CheckStatus {
        CheckStatusEvaluator.status(isDone: isDone, suggestedDate: suggestedDate, today: today)
    }

    /// 清单与首页是否展示：必做项始终展示；加做项启用后展示；
    /// 已完成的历史项即使之后取消启用也保留展示（需求文档 10.1：不自动清除已完成状态）。
    var isVisibleInPlan: Bool {
        isOptional ? (isEnabled || isDone) : true
    }

    var weekRangeText: String {
        Strings.Check.weeksRange(start: weekStart, end: weekEnd)
    }

    func matches(weeks: Int) -> Bool {
        weeks >= weekStart && weeks <= weekEnd
    }

    /// 是否为可删除项：必做项不可删。
    var isDeletable: Bool {
        isOptional || isCustom
    }

    static func make(from definition: CheckDefinition, lmp: Date, sortIndex: Int) -> CheckItem {
        CheckItem(
            planKey: definition.key,
            name: definition.name,
            weeksLabel: definition.weeksLabel,
            weekStart: definition.weekStart,
            weekEnd: definition.weekEnd,
            suggestedDate: CheckPlanCatalog.suggestedDate(for: definition, lmp: lmp),
            isOptional: definition.isOptional,
            isEnabled: !definition.isOptional,
            sortIndex: sortIndex,
            detail: definition.detail
        )
    }
}
