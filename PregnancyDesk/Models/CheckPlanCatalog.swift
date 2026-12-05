//
//  CheckPlanCatalog.swift
//  PregnancyDesk
//
//  产检计划固定清单（需求文档 7.3）。
//  必做 10 组：不可删，建议孕周固定，仅建议日期按末次月经推算。
//  按医嘱加做 6 项：默认关闭，可勾选启用，也可新增/删除自定义项。
//
//  注：加做项的孕周区间文档未逐项给出（仅 GBS 标注 35–37 周），
//  这里的区间为本实现的常规参考值，需产品方确认后调整。
//

import Foundation

struct CheckDefinition: Equatable {
    /// 稳定的业务键，用于首次播种与升级时对齐，不随用户改名而变。
    let key: String
    let name: String
    /// 列表左侧展示的孕周文案，如 "11–13 周 +6"、"40 周后"。
    let weeksLabel: String
    let weekStart: Int
    let weekEnd: Int
    /// 检查内容说明，展示在清单行下方的小字。
    let detail: String
    let isOptional: Bool
}

enum CheckPlanCatalog {

    static let required: [CheckDefinition] = [
        CheckDefinition(
            key: "required.ultrasound",
            name: "B 超确认宫内孕",
            weeksLabel: "6–8 周",
            weekStart: 6,
            weekEnd: 8,
            detail: "看胎心胎芽",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.record",
            name: "建档",
            weeksLabel: "9–11 周",
            weekStart: 9,
            weekEnd: 11,
            detail: "血常规、尿常规、肝肾功能、甲功、血型、传染病筛查、心电图",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.nt",
            name: "NT 检查",
            weeksLabel: "11–13 周 +6",
            weekStart: 11,
            weekEnd: 13,
            detail: "颈项透明层超声",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.down",
            name: "唐氏筛查或无创 DNA",
            weeksLabel: "16–20 周",
            weekStart: 16,
            weekEnd: 20,
            detail: "按医生建议选择其中一种",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.anomaly",
            name: "大排畸（系统 B 超）",
            weeksLabel: "20–24 周",
            weekStart: 20,
            weekEnd: 24,
            detail: "系统超声筛查",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.ogtt",
            name: "糖耐量试验 OGTT",
            weeksLabel: "24–28 周",
            weekStart: 24,
            weekEnd: 28,
            detail: "空腹及服糖后抽血",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.growth",
            name: "小排畸或生长 B 超",
            weeksLabel: "28–32 周",
            weekStart: 28,
            weekEnd: 32,
            detail: "开始每天数胎动",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.biweekly",
            name: "每两周产检",
            weeksLabel: "32–36 周",
            weekStart: 32,
            weekEnd: 36,
            detail: "血尿常规加胎心监护",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.weekly",
            name: "每周产检",
            weeksLabel: "36–40 周",
            weekStart: 36,
            weekEnd: 40,
            detail: "胎心监护、B 超估重、骨盆测量",
            isOptional: false
        ),
        CheckDefinition(
            key: "required.await",
            name: "待产",
            weeksLabel: "40 周后",
            weekStart: 40,
            weekEnd: 45,
            detail: "密切监测胎动和胎心",
            isOptional: false
        )
    ]

    static let optional: [CheckDefinition] = [
        CheckDefinition(
            key: "optional.thalassemia",
            name: "地中海贫血筛查",
            weeksLabel: "9–13 周",
            weekStart: 9,
            weekEnd: 13,
            detail: "按医嘱加做",
            isOptional: true
        ),
        CheckDefinition(
            key: "optional.torch",
            name: "TORCH 优生五项",
            weeksLabel: "9–13 周",
            weekStart: 9,
            weekEnd: 13,
            detail: "按医嘱加做",
            isOptional: true
        ),
        CheckDefinition(
            key: "optional.folate",
            name: "叶酸代谢基因",
            weeksLabel: "9–13 周",
            weekStart: 9,
            weekEnd: 13,
            detail: "按医嘱加做",
            isOptional: true
        ),
        CheckDefinition(
            key: "optional.vitamin",
            name: "维生素 D 与铁蛋白",
            weeksLabel: "12–16 周",
            weekStart: 12,
            weekEnd: 16,
            detail: "按医嘱加做",
            isOptional: true
        ),
        CheckDefinition(
            key: "optional.gbs",
            name: "GBS 筛查",
            weeksLabel: "35–37 周",
            weekStart: 35,
            weekEnd: 37,
            detail: "B 族链球菌筛查",
            isOptional: true
        ),
        CheckDefinition(
            key: "optional.hba1c",
            name: "糖化血红蛋白",
            weeksLabel: "24–28 周",
            weekStart: 24,
            weekEnd: 28,
            detail: "按医嘱加做",
            isOptional: true
        )
    ]

    /// 建议日期 = LMP + 区间起始周的第一天。
    static func suggestedDate(for definition: CheckDefinition, lmp: Date) -> Date {
        PregnancyCalculator.date(ofWeek: definition.weekStart, lmp: lmp)
    }

    static func allDefinitions() -> [CheckDefinition] {
        required + optional
    }
}
