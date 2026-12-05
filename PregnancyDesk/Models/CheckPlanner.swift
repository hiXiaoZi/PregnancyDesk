//
//  CheckPlanner.swift
//  PregnancyDesk
//
//  首页"检查"卡片与"下次产检"的取数规则（需求文档 7.2）。
//  纯函数，只依赖 CheckItem 的展示字段。
//

import Foundation

enum CheckPlanner {

    /// 本周该做：孕周落在区间内的可见项目。已完成的也展示，
    /// 由状态标签区分，避免"刚做完就消失"的困惑。
    static func itemsThisWeek(_ items: [CheckItem], weeks: Int) -> [CheckItem] {
        items
            .filter { $0.isVisibleInPlan && $0.matches(weeks: weeks) }
            .sorted { $0.sortIndex < $1.sortIndex }
    }

    /// 本周没有安排时，退回"离今天最近的一个未完成项"。
    static func nearestPending(_ items: [CheckItem], today: Date) -> CheckItem? {
        let pending = items.filter { $0.isVisibleInPlan && !$0.isDone }
        return pending.min {
            abs(DateUtils.daysBetween(today, $0.suggestedDate))
                < abs(DateUtils.daysBetween(today, $1.suggestedDate))
        }
    }

    /// 下次产检：今天及以后最早的一个未完成项。
    static func nextUpcoming(_ items: [CheckItem], today: Date) -> CheckItem? {
        items
            .filter { $0.isVisibleInPlan && !$0.isDone }
            .filter { DateUtils.daysBetween(today, $0.suggestedDate) >= 0 }
            .min { $0.suggestedDate < $1.suggestedDate }
    }

    static func daysUntil(_ item: CheckItem, today: Date) -> Int {
        DateUtils.daysBetween(today, item.suggestedDate)
    }

    /// 首页卡片主体：本周该做优先，否则退回最近的未完成项。
    static func cardItems(_ items: [CheckItem], weeks: Int, today: Date) -> [CheckItem] {
        let current = itemsThisWeek(items, weeks: weeks)
        if !current.isEmpty { return current }
        if let fallback = nearestPending(items, today: today) { return [fallback] }
        return []
    }
}
