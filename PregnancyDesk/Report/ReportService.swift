//
//  ReportService.swift
//  PregnancyDesk
//
//  报告单的写入与删除。导入流程统一经过这里，保证：
//  先落盘再建记录（存储不足时不会产生半截数据）、删除记录同时删文件。
//

import Foundation
import SwiftData
import UIKit

@MainActor
enum ReportService {

    /// 导入一份图片数据（相册原图），生成一条报告单记录。
    @discardableResult
    static func importData(
        _ data: Data,
        name: String,
        category: ReportCategory,
        date: Date,
        relatedCheckUID: UUID? = nil,
        note: String = "",
        context: ModelContext
    ) throws -> Report {
        let fileName = try ReportStore.save(data: data)
        let report = Report(
            date: date,
            name: name,
            category: category,
            fileName: fileName,
            relatedCheckUID: relatedCheckUID,
            note: note
        )
        context.insert(report)
        try context.save()
        return report
    }

    /// 导入一张相机拍摄的图片。
    @discardableResult
    static func importImage(
        _ image: UIImage,
        name: String,
        category: ReportCategory,
        date: Date,
        relatedCheckUID: UUID? = nil,
        note: String = "",
        context: ModelContext
    ) throws -> Report {
        let fileName = try ReportStore.save(image: image)
        let report = Report(
            date: date,
            name: name,
            category: category,
            fileName: fileName,
            relatedCheckUID: relatedCheckUID,
            note: note
        )
        context.insert(report)
        try context.save()
        return report
    }

    static func delete(_ report: Report, context: ModelContext) {
        ReportStore.delete(fileName: report.fileName)
        context.delete(report)
        try? context.save()
    }

    /// 批量导入的默认名称：没有关联产检项时用日期命名，避免列表里全是空白。
    static func defaultName(for date: Date) -> String {
        "\(DateUtils.Text.monthDay(date)) 报告单"
    }
}
