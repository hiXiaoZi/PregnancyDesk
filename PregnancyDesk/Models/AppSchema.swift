//
//  AppSchema.swift
//  PregnancyDesk
//
//  SwiftData 容器与首次播种。所有数据只落本机沙盒，无云同步（NFR-02 / NFR-05）。
//

import Foundation
import SwiftData

enum AppSchema {

    /// 全部实体，顺序不影响迁移，但集中一处便于维护。
    static let models: [any PersistentModel.Type] = [
        UserProfile.self,
        CheckItem.self,
        DailyTemplate.self,
        DailyTask.self,
        HealthRecord.self,
        Report.self,
        ShoppingItem.self
    ]

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(models)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}

enum AppDataSeeder {

    /// 首次播种：产检计划 + 打卡项目定义。可重复调用，已有数据时不做任何改动。
    static func seedIfNeeded(context: ModelContext, profile: UserProfile) {
        seedChecks(context: context, profile: profile)
        seedTemplates(context: context)
        if context.hasChanges {
            try? context.save()
        }
    }

    static func profile(in context: ModelContext) -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return (try? context.fetch(descriptor))?.first
    }

    // MARK: 产检计划

    private static func seedChecks(context: ModelContext, profile: UserProfile) {
        let existing = (try? context.fetch(FetchDescriptor<CheckItem>())) ?? []
        guard existing.isEmpty else { return }

        for (index, definition) in CheckPlanCatalog.required.enumerated() {
            let item = CheckItem.make(from: definition, lmp: profile.lmpDate, sortIndex: index)
            context.insert(item)
        }

        for (offset, definition) in CheckPlanCatalog.optional.enumerated() {
            let item = CheckItem.make(from: definition, lmp: profile.lmpDate, sortIndex: 100 + offset)
            item.isEnabled = false
            context.insert(item)
        }
    }

    /// 末次月经改变后重算建议日期。已完成状态与备注一律不动（需求文档 10.1）。
    static func reschedule(context: ModelContext, profile: UserProfile) {
        let items = (try? context.fetch(FetchDescriptor<CheckItem>())) ?? []
        let definitions = Dictionary(
            uniqueKeysWithValues: CheckPlanCatalog.allDefinitions().map { ($0.key, $0) }
        )

        for item in items where !item.isCustom {
            guard let definition = definitions[item.planKey] else { continue }
            item.suggestedDate = CheckPlanCatalog.suggestedDate(for: definition, lmp: profile.lmpDate)
        }
        try? context.save()
    }

    // MARK: 打卡项目

    private static func seedTemplates(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<DailyTemplate>())) ?? []
        guard existing.isEmpty else { return }

        var index = 0
        for type in DailyTaskType.ordered {
            if type == .water {
                context.insert(
                    DailyTemplate(
                        type: .water,
                        name: DailyTaskType.waterTaskName,
                        sortIndex: index
                    )
                )
                index += 1
                continue
            }
            for name in type.presetNames {
                context.insert(DailyTemplate(type: type, name: name, sortIndex: index))
                index += 1
            }
        }
    }
}
