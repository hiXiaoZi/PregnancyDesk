//
//  DateInputResolver.swift
//  PregnancyDesk
//
//  末次月经与预产期的互推规则（需求文档 3.2），同时用于引导页与设置页。
//
//  规则：
//  - 只填一个：另一个按 280 天推算。
//  - 两个都填：以最后修改的字段为准，另一字段被覆盖；
//    若两者原本相差偏离 280 天超过 7 天，标记 conflict，保存时轻提示一次。
//  - 末次月经晚于今天：拒绝保存。
//

import Foundation

enum DateInputField {
    case lmp
    case edd
}

struct ResolvedDates: Equatable {
    let lmp: Date
    let edd: Date
    /// 两个日期互相矛盾且偏离超过 7 天，需要提示一次。
    let didConflict: Bool
}

enum DateInputError: Error, Equatable {
    case empty
    case lmpInFuture

    var message: String {
        switch self {
        case .empty: return Strings.Onboarding.missingDate
        case .lmpInFuture: return Strings.Gestation.lmpInFuture
        }
    }
}

enum DateInputResolver {

    /// 允许的偏差范围：两日期差值与 280 天相差不超过 7 天视为不矛盾。
    static let conflictToleranceDays = 7

    static func resolve(
        lmp: Date?,
        edd: Date?,
        lastEdited: DateInputField,
        today: Date
    ) throws -> ResolvedDates {
        let todayStart = DateUtils.startOfDay(today)

        switch (lmp, edd) {
        case (nil, nil):
            throw DateInputError.empty

        case let (lmpValue?, nil):
            let lmpDay = DateUtils.startOfDay(lmpValue)
            guard lmpDay <= todayStart else { throw DateInputError.lmpInFuture }
            return ResolvedDates(
                lmp: lmpDay,
                edd: PregnancyCalculator.edd(fromLMP: lmpDay),
                didConflict: false
            )

        case let (nil, eddValue?):
            let eddDay = DateUtils.startOfDay(eddValue)
            let derivedLMP = PregnancyCalculator.lmp(fromEDD: eddDay)
            return ResolvedDates(lmp: derivedLMP, edd: eddDay, didConflict: false)

        case let (lmpValue?, eddValue?):
            let lmpDay = DateUtils.startOfDay(lmpValue)
            let eddDay = DateUtils.startOfDay(eddValue)
            let gap = DateUtils.daysBetween(lmpDay, eddDay)
            let didConflict = abs(gap - PregnancyCalculator.standardGestationDays) > conflictToleranceDays

            switch lastEdited {
            case .lmp:
                guard lmpDay <= todayStart else { throw DateInputError.lmpInFuture }
                return ResolvedDates(
                    lmp: lmpDay,
                    edd: PregnancyCalculator.edd(fromLMP: lmpDay),
                    didConflict: didConflict
                )
            case .edd:
                // 用户最后改的是预产期，以预产期为准反推末次月经。
                return ResolvedDates(
                    lmp: PregnancyCalculator.lmp(fromEDD: eddDay),
                    edd: eddDay,
                    didConflict: didConflict
                )
            }
        }
    }
}
