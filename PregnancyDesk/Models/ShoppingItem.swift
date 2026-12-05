//
//  ShoppingItem.swift
//  PregnancyDesk
//
//  购物条目（需求文档 7.12 / 9）。预算为整数人民币元。
//

import Foundation
import SwiftData

enum ShoppingCategory: String, CaseIterable {
    case maternity
    case nutrition
    case checkupAndHospital
    case hospitalBag
    case baby

    var title: String {
        switch self {
        case .maternity: return "孕妇装"
        case .nutrition: return "营养品"
        case .checkupAndHospital: return "产检及住院用品"
        case .hospitalBag: return "待产包"
        case .baby: return "宝宝用品"
        }
    }

    /// 固定展示顺序。
    static let ordered: [ShoppingCategory] = [
        .maternity, .nutrition, .checkupAndHospital, .hospitalBag, .baby
    ]
}

enum ShoppingPriority: String, CaseIterable {
    case high
    case medium
    case low

    var title: String {
        switch self {
        case .high: return Strings.Shopping.priorityHigh
        case .medium: return Strings.Shopping.priorityMedium
        case .low: return Strings.Shopping.priorityLow
        }
    }

    /// 排序权重，高优先级排在前面。
    var rank: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }

    static let ordered: [ShoppingPriority] = [.high, .medium, .low]
}

@Model
final class ShoppingItem {

    @Attribute(.unique) var uid: UUID
    var name: String
    var categoryRaw: String
    /// 预算金额，整数元。
    var budget: Int
    var priorityRaw: String
    var isBought: Bool
    var boughtAt: Date?
    var imageOrLink: String
    var note: String
    var createdAt: Date

    init(
        uid: UUID = UUID(),
        name: String,
        category: ShoppingCategory,
        budget: Int = 0,
        priority: ShoppingPriority = .medium,
        isBought: Bool = false,
        imageOrLink: String = "",
        note: String = "",
        createdAt: Date = Date()
    ) {
        self.uid = uid
        self.name = name
        self.categoryRaw = category.rawValue
        self.budget = max(budget, 0)
        self.priorityRaw = priority.rawValue
        self.isBought = isBought
        self.boughtAt = isBought ? DateUtils.startOfDay(createdAt) : nil
        self.imageOrLink = imageOrLink
        self.note = note
        self.createdAt = createdAt
    }

    var category: ShoppingCategory {
        get { ShoppingCategory(rawValue: categoryRaw) ?? .maternity }
        set { categoryRaw = newValue.rawValue }
    }

    var priority: ShoppingPriority {
        get { ShoppingPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    /// 标记已买/未买，同步维护购买时间，供"本月已花"归集。
    func setBought(_ bought: Bool, on date: Date = Date()) {
        isBought = bought
        boughtAt = bought ? DateUtils.startOfDay(date) : nil
    }

    var spendEntry: ShoppingSpendEntry {
        ShoppingSpendEntry(
            amount: budget,
            isBought: isBought,
            boughtAt: boughtAt,
            createdAt: createdAt
        )
    }
}
