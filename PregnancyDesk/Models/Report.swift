//
//  Report.swift
//  PregnancyDesk
//
//  报告单（需求文档 7.8–7.11 / 9）。一张图片对应一条记录，
//  便于"批量导入后单张修改"；图片存沙盒 Documents/Reports，库里只存文件名。
//

import Foundation
import SwiftData

enum ReportCategory: String, CaseIterable {
    case ultrasound
    case blood
    case ecg
    case other

    var title: String {
        switch self {
        case .ultrasound: return "B 超"
        case .blood: return "抽血化验"
        case .ecg: return "心电图"
        case .other: return "其他"
        }
    }

    static let filterAllTitle = Strings.Report.categoryAll
}

@Model
final class Report {

    @Attribute(.unique) var uid: UUID
    var date: Date
    var name: String
    var categoryRaw: String

    /// 沙盒内文件名，例如 "3F2A...jpg"。
    var fileName: String
    /// 关联的产检项 uid，可为空。
    var relatedCheckUID: UUID?
    var note: String
    var createdAt: Date

    init(
        uid: UUID = UUID(),
        date: Date,
        name: String,
        category: ReportCategory,
        fileName: String,
        relatedCheckUID: UUID? = nil,
        note: String = "",
        createdAt: Date = Date()
    ) {
        self.uid = uid
        self.date = DateUtils.startOfDay(date)
        self.name = name
        self.categoryRaw = category.rawValue
        self.fileName = fileName
        self.relatedCheckUID = relatedCheckUID
        self.note = note
        self.createdAt = createdAt
    }

    var category: ReportCategory {
        get { ReportCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var imageURL: URL {
        ReportStore.fileURL(for: fileName)
    }
}

extension ReportCategory {

    /// 从产检项名称推断分类，仅用于导入时预填，用户可随时改。
    /// 只做关键词归类，不解析、不判断任何检查结果。
    static func inferred(fromCheckName name: String) -> ReportCategory {
        if name.contains("心电图") { return .ecg }
        if name.contains("B 超") || name.contains("B超") || name.contains("超声") || name.contains("彩超") {
            return .ultrasound
        }
        if name.contains("血") || name.contains("糖") || name.contains("唐氏")
            || name.contains("DNA") || name.contains("OGTT") {
            return .blood
        }
        return .other
    }
}
