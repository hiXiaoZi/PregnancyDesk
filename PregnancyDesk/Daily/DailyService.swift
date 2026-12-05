//
//  DailyService.swift
//  PregnancyDesk
//
//  每日打卡的读写入入口（需求文档 7.5 / 10.5）：
//  - 每天首次进入时按定义补齐当日任务，历史记录保留；
//  - 喝水累计 200ml 一档、300ms 节流、不低于 0；
//  - 打卡项目自定义新增、预置项隐藏、自定义项删除。
//

import Foundation
import SwiftData

@MainActor
enum DailyService {

    /// 连续点击 ＋200 的最小间隔。
    static let waterThrottleInterval: TimeInterval = 0.3

    private static var lastWaterActionAt: Date?

    // MARK: - 读取

    static func tasks(for date: Date, context: ModelContext) -> [DailyTask] {
        let dayKey = DateUtils.dayKey(for: date)
        let descriptor = FetchDescriptor<DailyTask>(predicate: #Predicate { $0.dayKey == dayKey })
        return (try? context.fetch(descriptor)) ?? []
    }

    /// 补齐当日任务：只按未隐藏的定义创建缺失项，已存在的保持原状。
    @discardableResult
    static func ensureTasks(
        for date: Date,
        templates: [DailyTemplate],
        context: ModelContext
    ) -> [DailyTask] {
        var existing = tasks(for: date, context: context)

        let visibleTemplates = templates.filter { !$0.isHidden }.sorted { $0.sortIndex < $1.sortIndex }
        var didInsert = false

        for template in visibleTemplates {
            let alreadyExists = existing.contains { task in
                task.typeRaw == template.typeRaw && task.name == template.name
            }
            guard !alreadyExists else { continue }

            let task = DailyTask(
                date: date,
                type: template.type,
                name: template.name,
                sortIndex: template.sortIndex
            )
            context.insert(task)
            existing.append(task)
            didInsert = true
        }

        if didInsert {
            try? context.save()
        }
        return existing.sorted { $0.sortIndex < $1.sortIndex }
    }

    /// 当日可见任务：过滤掉定义已被隐藏的项目。
    static func visibleTasks(_ tasks: [DailyTask], templates: [DailyTemplate]) -> [DailyTask] {
        let visibleKeys = Set(templates.filter { !$0.isHidden }.map { DailyTemplate.makeKey(type: $0.type, name: $0.name) })
        return tasks
            .filter { visibleKeys.contains(DailyTemplate.makeKey(type: $0.type, name: $0.name)) }
            .sorted { $0.sortIndex < $1.sortIndex }
    }

    // MARK: - 喝水

    /// 累加/扣减喝水量，带 300ms 节流，避免快速连点重复计数。
    static func adjustWater(by delta: Int, task: DailyTask, goal: Int, context: ModelContext) {
        let now = Date()
        if let last = lastWaterActionAt, now.timeIntervalSince(last) < waterThrottleInterval {
            return
        }
        lastWaterActionAt = now

        task.value = WaterMath.adjust(task.value, by: delta)
        task.refreshWaterCompletion(goal: goal)
        try? context.save()
    }

    static func setWaterTotal(_ total: Int, task: DailyTask, goal: Int, context: ModelContext) {
        task.value = min(max(total, 0), WaterMath.intakeUpperBound)
        task.refreshWaterCompletion(goal: goal)
        try? context.save()
    }

    // MARK: - 勾选

    static func toggle(_ task: DailyTask, context: ModelContext) {
        guard !task.isWater else { return }
        task.isDone.toggle()
        try? context.save()
        Haptics.impact()
    }

    // MARK: - 项目定义

    @discardableResult
    static func addCustomTemplate(
        type: DailyTaskType,
        name: String,
        templates: [DailyTemplate],
        date: Date,
        context: ModelContext
    ) -> DailyTemplate? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, type != .water else { return nil }

        let key = DailyTemplate.makeKey(type: type, name: trimmed)
        guard !templates.contains(where: { $0.templateKey == key }) else { return nil }

        let nextIndex = (templates.filter { $0.type == type }.map(\.sortIndex).max() ?? 0) + 1
        let template = DailyTemplate(type: type, name: trimmed, isCustom: true, sortIndex: nextIndex)
        context.insert(template)

        let task = DailyTask(date: date, type: type, name: trimmed, isCustom: true, sortIndex: nextIndex)
        context.insert(task)

        try? context.save()
        return template
    }

    /// 预置项只允许隐藏；隐藏时移除当天条目，历史打卡记录保留。
    static func setHidden(_ hidden: Bool, template: DailyTemplate, date: Date, context: ModelContext) {
        guard !template.isCustom else { return }
        template.isHidden = hidden

        if hidden {
            let dayKey = DateUtils.dayKey(for: date)
            let todays = tasks(for: date, context: context)
            for task in todays where task.dayKey == dayKey
                && task.typeRaw == template.typeRaw
                && task.name == template.name
                && !task.isDone {
                context.delete(task)
            }
        }
        try? context.save()
    }

    /// 删除自定义项，连同其历史打卡记录一起移除（删除前已二次确认）。
    static func deleteCustomTemplate(_ template: DailyTemplate, context: ModelContext) {
        guard template.isCustom else { return }
        let typeRaw = template.typeRaw
        let name = template.name

        let allTasks = (try? context.fetch(FetchDescriptor<DailyTask>())) ?? []
        for task in allTasks where task.typeRaw == typeRaw && task.name == name {
            context.delete(task)
        }
        context.delete(template)
        try? context.save()
    }
}
