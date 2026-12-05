//
//  WidgetSnapshotWriter.swift
//  PregnancyDesk
//
//  把首页所需的最小数据集合写入 App Group，供小组件读取（需求文档 8.5）。
//  每次数据变更、回到前台、跨天时调用，写入后刷新小组件时间线。
//

import Foundation
import SwiftData
import WidgetKit

enum WidgetSnapshotBuilder {

    static func make(
        profile: UserProfile,
        checks: [CheckItem],
        tasks: [DailyTask],
        healthRecord: HealthRecord?,
        today: Date
    ) -> WidgetSnapshot {
        let age = profile.gestationalAge(on: today)
        let remaining = profile.daysRemaining(on: today)

        let visibleTasks = tasks.filter { $0.dayKey == DateUtils.dayKey(for: today) }
        let doneCount = visibleTasks.filter(\.isDone).count

        let moveTasks = visibleTasks.filter { $0.type == .move }
        let careTasks = visibleTasks.filter { $0.type == .care }
        let waterTask = visibleTasks.first(where: \.isWater)

        let nextCheck = CheckPlanner.nextUpcoming(checks, today: today)

        return WidgetSnapshot(
            weeks: age.weeks,
            days: age.days,
            daysRemaining: remaining,
            overdueDays: remaining < 0 ? abs(remaining) : nil,
            waterDoneMl: waterTask?.value ?? 0,
            waterGoalMl: profile.waterGoal,
            moveDone: moveTasks.filter(\.isDone).count,
            moveTotal: moveTasks.count,
            careDone: careTasks.filter(\.isDone).count,
            careTotal: careTasks.count,
            todayDone: doneCount,
            todayTotal: visibleTasks.count,
            moodEmoji: healthRecord?.mood?.emoji,
            nextCheckName: nextCheck?.name,
            nextCheckDays: nextCheck.map { CheckPlanner.daysUntil($0, today: today) },
            updatedAt: Date()
        )
    }
}

@MainActor
enum WidgetSnapshotWriter {

    static func refresh(context: ModelContext, today: Date = Date()) {
        guard let profile = AppDataSeeder.profile(in: context) else {
            WidgetSharedStore.clear()
            WidgetCenter.shared.reloadAllTimelines()
            return
        }

        let checks = (try? context.fetch(FetchDescriptor<CheckItem>())) ?? []
        let dayKey = DateUtils.dayKey(for: today)
        let tasks = (try? context.fetch(
            FetchDescriptor<DailyTask>(predicate: #Predicate { $0.dayKey == dayKey })
        )) ?? []
        let healthRecord = (try? context.fetch(
            FetchDescriptor<HealthRecord>(predicate: #Predicate { $0.dayKey == dayKey })
        ))?.first

        let snapshot = WidgetSnapshotBuilder.make(
            profile: profile,
            checks: checks,
            tasks: tasks,
            healthRecord: healthRecord,
            today: today
        )
        WidgetSharedStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
