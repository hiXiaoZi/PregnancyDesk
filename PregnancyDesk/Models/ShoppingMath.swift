//
//  ShoppingMath.swift
//  PregnancyDesk
//
//  购物预算口径（需求文档 7.12）：
//  本月已花 = 本月内标记已买条目的预算金额之和，跨月自然归零；
//  总预算为设置项，超预算时进度条改用警示色。
//
//  金额单位为人民币整数元，不显示小数（需求文档 14.1）。
//

import Foundation

/// 预算计算所需的纯数据视图，避免把 SwiftData 实体带进单元测试。
struct ShoppingSpendEntry: Equatable {
    let amount: Int
    let isBought: Bool
    let boughtAt: Date?
    let createdAt: Date

    /// 归属月份：优先取购买时间，未记录时退回创建时间。
    var attributionDate: Date { boughtAt ?? createdAt }
}

enum ShoppingMath {

    static let defaultMonthlyBudget = 3000

    static func spentThisMonth(entries: [ShoppingSpendEntry], month: Date) -> Int {
        let key = DateUtils.monthKey(for: month)
        return entries
            .filter { $0.isBought && DateUtils.monthKey(for: $0.attributionDate) == key }
            .reduce(0) { $0 + max($1.amount, 0) }
    }

    static func isOverBudget(spent: Int, budget: Int) -> Bool {
        budget > 0 && spent > budget
    }

    static func remaining(spent: Int, budget: Int) -> Int {
        budget - spent
    }

    static func progress(spent: Int, budget: Int) -> Double {
        guard budget > 0 else { return 0 }
        return min(max(Double(spent) / Double(budget), 0), 1)
    }
}
