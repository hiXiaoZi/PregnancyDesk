//
//  CheckStatus.swift
//  PregnancyDesk
//
//  检查项三态判定（需求文档 7.2）：
//  未完成（粉色描边）/ 已完成（灰底）/ 已错过（灰字）。
//  已错过 = 未完成且建议日期早于今天。
//

import Foundation

enum CheckStatus: String, Equatable {
    case pending
    case done
    case missed

    var title: String {
        switch self {
        case .pending: return Strings.Check.statusPending
        case .done: return Strings.Check.statusDone
        case .missed: return Strings.Check.statusMissed
        }
    }
}

enum CheckStatusEvaluator {

    static func status(isDone: Bool, suggestedDate: Date, today: Date) -> CheckStatus {
        if isDone { return .done }
        return DateUtils.daysBetween(suggestedDate, today) > 0 ? .missed : .pending
    }
}
