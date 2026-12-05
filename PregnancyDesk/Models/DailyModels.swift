//
//  DailyModels.swift
//  PregnancyDesk
//
//  每日打卡（需求文档 7.5 / 9）。
//
//  DailyTemplate 保存"有哪些项目、是否隐藏"的定义（文档未显式列出该实体，
//  但"预置项可隐藏、自定义项可删"必须有地方持久化定义，故拆出）；
//  DailyTask 保存"某天某项目是否完成"，按 dayKey + type + name 唯一。
//

import Foundation
import SwiftData

// MARK: - 项目定义

@Model
final class DailyTemplate {

    @Attribute(.unique) var templateKey: String
    var typeRaw: String
    var name: String
    var isHidden: Bool
    var isCustom: Bool
    var sortIndex: Int

    init(type: DailyTaskType, name: String, isHidden: Bool = false, isCustom: Bool = false, sortIndex: Int) {
        self.templateKey = DailyTemplate.makeKey(type: type, name: name)
        self.typeRaw = type.rawValue
        self.name = name
        self.isHidden = isHidden
        self.isCustom = isCustom
        self.sortIndex = sortIndex
    }

    var type: DailyTaskType {
        get { DailyTaskType(rawValue: typeRaw) ?? .care }
        set { typeRaw = newValue.rawValue }
    }

    static func makeKey(type: DailyTaskType, name: String) -> String {
        "\(type.rawValue)|\(name)"
    }
}

// MARK: - 当日打卡

@Model
final class DailyTask {

    /// yyyy-MM-dd|type|name，满足"按 date + type + name 唯一"。
    @Attribute(.unique) var taskKey: String
    var dayKey: String
    var date: Date

    var typeRaw: String
    var name: String
    var isDone: Bool
    /// 仅喝水使用：当日累计毫升数。
    var value: Int

    var isCustom: Bool
    var sortIndex: Int

    init(
        date: Date,
        type: DailyTaskType,
        name: String,
        isDone: Bool = false,
        value: Int = 0,
        isCustom: Bool = false,
        sortIndex: Int = 0
    ) {
        let day = DateUtils.startOfDay(date)
        let dayKey = DateUtils.dayKey(for: day)
        self.taskKey = DailyTask.makeKey(dayKey: dayKey, type: type, name: name)
        self.dayKey = dayKey
        self.date = day
        self.typeRaw = type.rawValue
        self.name = name
        self.isDone = isDone
        self.value = value
        self.isCustom = isCustom
        self.sortIndex = sortIndex
    }

    var type: DailyTaskType {
        get { DailyTaskType(rawValue: typeRaw) ?? .care }
        set { typeRaw = newValue.rawValue }
    }

    var isWater: Bool { type == .water }

    static func makeKey(dayKey: String, type: DailyTaskType, name: String) -> String {
        "\(dayKey)|\(type.rawValue)|\(name)"
    }

    /// 喝水按毫升累计判断完成，其余按勾选状态。
    func refreshWaterCompletion(goal: Int) {
        guard isWater else { return }
        isDone = WaterMath.isReached(done: value, goal: goal)
    }
}
