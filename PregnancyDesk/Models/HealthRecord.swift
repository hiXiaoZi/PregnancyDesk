//
//  HealthRecord.swift
//  PregnancyDesk
//
//  当日身体记录（需求文档 7.7 / 9）。每天最多一条，按 dayKey 唯一。
//

import Foundation
import SwiftData

// MARK: - 枚举选项

enum BowelState: String, CaseIterable {
    case normal
    case dry
    case loose

    var title: String {
        switch self {
        case .normal: return Strings.Health.bowelNormal
        case .dry: return Strings.Health.bowelDry
        case .loose: return Strings.Health.bowelLoose
        }
    }
}

/// 心情五档，从低到高。
enum Mood: Int, CaseIterable {
    case veryLow = 1
    case low = 2
    case neutral = 3
    case good = 4
    case great = 5

    var emoji: String {
        switch self {
        case .veryLow: return "😢"
        case .low: return "😕"
        case .neutral: return "😐"
        case .good: return "🙂"
        case .great: return "😊"
        }
    }

    /// 仅用于图表纵轴数值。
    var score: Int { rawValue }
}

enum SymptomCatalog {
    /// 需求文档 7.7 的六项预置症状。
    static let presets = ["孕吐", "腰酸", "水肿", "头晕", "失眠", "胃胀"]
}

enum SupplementCatalog {
    /// 需求文档 7.7 的五项营养补充。
    static let presets = ["叶酸", "钙", "铁", "DHA", "维生素 D"]
}

// MARK: - 记录

@Model
final class HealthRecord {

    @Attribute(.unique) var dayKey: String
    var date: Date

    /// 34.0–42.0℃，一位小数，可空。
    var temperature: Double?
    /// 30–150kg，一位小数，可空。
    var weight: Double?

    var bowelRaw: String?
    /// 1–5，可空。
    var moodRaw: Int?
    var moodNote: String

    var symptomsRaw: [String]
    var supplementsRaw: [String]
    var note: String

    var updatedAt: Date

    init(date: Date) {
        let day = DateUtils.startOfDay(date)
        self.dayKey = DateUtils.dayKey(for: day)
        self.date = day
        self.temperature = nil
        self.weight = nil
        self.bowelRaw = nil
        self.moodRaw = nil
        self.moodNote = ""
        self.symptomsRaw = []
        self.supplementsRaw = []
        self.note = ""
        self.updatedAt = Date()
    }

    // MARK: 派生

    var bowel: BowelState? {
        get { bowelRaw.flatMap(BowelState.init(rawValue:)) }
        set { bowelRaw = newValue?.rawValue }
    }

    var mood: Mood? {
        get { moodRaw.flatMap(Mood.init(rawValue:)) }
        set { moodRaw = newValue?.rawValue }
    }

    var symptoms: [String] {
        get { symptomsRaw }
        set { symptomsRaw = newValue }
    }

    var supplements: [String] {
        get { supplementsRaw }
        set { supplementsRaw = newValue }
    }

    /// 首页概要是否有任何内容可展示。
    var hasAnyContent: Bool {
        temperature != nil
            || weight != nil
            || bowelRaw != nil
            || moodRaw != nil
            || !moodNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !symptomsRaw.isEmpty
            || !supplementsRaw.isEmpty
            || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
