//
//  DailyCatalog.swift
//  PregnancyDesk
//
//  每日打卡的三组类型与预置项目（需求文档 7.5）。
//  预置项不可删除、可隐藏；自定义项可删除。
//

import Foundation

enum DailyTaskType: String, Codable, CaseIterable {
    case water
    case move
    case care

    var title: String {
        switch self {
        case .water: return Strings.Daily.water
        case .move: return Strings.Daily.move
        case .care: return Strings.Daily.care
        }
    }

    /// 预置项目名称。喝水是单条累计型任务，故没有预置项列表。
    var presetNames: [String] {
        switch self {
        case .water: return []
        case .move: return ["散步 30 分钟", "孕妇瑜伽", "盆底肌练习"]
        case .care: return ["涂妊娠油", "护肤", "泡脚", "早睡"]
        }
    }

    /// 喝水任务在 DailyTask / DailyTemplate 中的固定名称。
    static let waterTaskName = "water"

    /// 展示顺序：喝水 → 运动 → 护理。
    static let ordered: [DailyTaskType] = [.water, .move, .care]
}

enum DailyCatalog {

    /// 默认喝水目标 1700ml。
    static let defaultWaterGoal = 1700
}
