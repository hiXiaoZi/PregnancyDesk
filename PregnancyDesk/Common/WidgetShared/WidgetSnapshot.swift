//
//  WidgetSnapshot.swift
//  PregnancyDesk
//
//  App 与 Widget 之间唯一的数据通道。App 在数据变化与回到前台时写快照，
//  Widget 只读快照，两者通过 App Group UserDefaults 通信。
//  约束：只同步展示所需的标量，不同步任何原始健康数据明细。
//

import Foundation

struct WidgetSnapshot: Codable, Equatable {

    var weeks: Int
    var days: Int
    var daysRemaining: Int
    /// 预产期已过的天数，未超期时为 nil。
    var overdueDays: Int?

    var waterDoneMl: Int
    var waterGoalMl: Int
    var moveDone: Int
    var moveTotal: Int
    var careDone: Int
    var careTotal: Int
    var todayDone: Int
    var todayTotal: Int

    /// 当日心情表情，未记录为 nil。
    var moodEmoji: String?
    var nextCheckName: String?
    var nextCheckDays: Int?

    var updatedAt: Date

    static let placeholder = WidgetSnapshot(
        weeks: 20,
        days: 3,
        daysRemaining: 138,
        overdueDays: nil,
        waterDoneMl: 900,
        waterGoalMl: 1700,
        moveDone: 1,
        moveTotal: 3,
        careDone: 2,
        careTotal: 4,
        todayDone: 4,
        todayTotal: 8,
        moodEmoji: "🙂",
        nextCheckName: "大排畸（系统 B 超）",
        nextCheckDays: 6,
        updatedAt: Date()
    )

    /// 打卡完成比例，用于中尺寸进度环。
    var todayProgress: Double {
        guard todayTotal > 0 else { return 0 }
        return min(Double(todayDone) / Double(todayTotal), 1)
    }
}

/// App Group 读写封装，两个 target 共用。
enum WidgetSharedStore {

    /// 与 `PregnancyDesk.entitlements` / Widget entitlements 中的 group 保持一致。
    static let appGroupID = "group.com.example.pregnancydesk"
    static let snapshotKey = "widget.snapshot"

    static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    static func save(_ snapshot: WidgetSnapshot) {
        guard let defaults = sharedDefaults,
              let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: snapshotKey)
    }

    static func load() -> WidgetSnapshot? {
        guard let defaults = sharedDefaults,
              let data = defaults.data(forKey: snapshotKey) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    static func clear() {
        sharedDefaults?.removeObject(forKey: snapshotKey)
    }
}
