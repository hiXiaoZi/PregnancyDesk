//
//  ReportStore.swift
//  PregnancyDesk
//
//  报告单图片的沙盒读写（需求文档 7.11、9、10.4）。
//  图片原样写入 Documents/Reports，不压缩、不上传；数据库只存文件名。
//  存储不足时抛出明确错误，绝不留下半截文件。
//

import Foundation
import UIKit

enum ReportImportError: LocalizedError, Equatable {
    case insufficientStorage
    case tooManyImages
    case writeFailed

    var errorDescription: String? {
        switch self {
        case .insufficientStorage: return Strings.Report.storageInsufficient
        case .tooManyImages: return Strings.Report.tooManyImages
        case .writeFailed: return Strings.Report.importFailed
        }
    }
}

enum ReportStore {

    static let folderName = "Reports"
    /// 单次导入上限（需求文档 7.11）。
    static let maximumBatchCount = 20
    /// 超过 20MB 只提示，不阻止导入。
    static let largeFileThreshold: Int64 = 20 * 1024 * 1024
    /// 写入前预留的空间余量。
    private static let safetyMargin: Int64 = 20 * 1024 * 1024

    static var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static var folderURL: URL {
        documentsURL.appendingPathComponent(folderName, isDirectory: true)
    }

    static func fileURL(for fileName: String) -> URL {
        folderURL.appendingPathComponent(fileName, isDirectory: false)
    }

    static func ensureFolderExists() throws {
        let manager = FileManager.default
        if !manager.fileExists(atPath: folderURL.path) {
            try manager.createDirectory(at: folderURL, withIntermediateDirectories: true)
        }
    }

    static func fileExists(_ fileName: String) -> Bool {
        FileManager.default.fileExists(atPath: fileURL(for: fileName).path)
    }

    /// 剩余可用空间（字节）。
    static func freeDiskBytes() -> Int64 {
        guard let attributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
              let number = attributes[.systemFreeSize] as? NSNumber else {
            return 0
        }
        return number.int64Value
    }

    /// 原样写入图片数据，返回生成的文件名。
    static func save(data: Data) throws -> String {
        guard !data.isEmpty else { throw ReportImportError.writeFailed }
        let required = Int64(data.count) + safetyMargin
        guard freeDiskBytes() > required else {
            throw ReportImportError.insufficientStorage
        }

        do {
            try ensureFolderExists()
        } catch {
            throw ReportImportError.writeFailed
        }

        let fileName = "\(UUID().uuidString).\(detectExtension(data))"
        let url = fileURL(for: fileName)

        do {
            try data.write(to: url, options: [.atomic])
        } catch {
            // 清理可能产生的残留，保证不出现半截数据。
            try? FileManager.default.removeItem(at: url)
            if freeDiskBytes() <= required {
                throw ReportImportError.insufficientStorage
            }
            throw ReportImportError.writeFailed
        }
        return fileName
    }

    /// 相机拍摄的图片没有原始文件，按高质量 JPEG 落盘。
    static func save(image: UIImage) throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.95) else {
            throw ReportImportError.writeFailed
        }
        return try save(data: data)
    }

    static func delete(fileName: String) {
        try? FileManager.default.removeItem(at: fileURL(for: fileName))
    }

    /// 清除全部数据时调用，整目录删除。
    static func deleteAllFiles() {
        try? FileManager.default.removeItem(at: folderURL)
    }

    static func loadImage(fileName: String) -> UIImage? {
        UIImage(contentsOfFile: fileURL(for: fileName).path)
    }

    /// 依据文件头判断真实格式，避免扩展名与实际内容不符。
    static func detectExtension(_ data: Data) -> String {
        let pngSignature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
        if data.count >= pngSignature.count, Array(data.prefix(pngSignature.count)) == pngSignature {
            return "png"
        }
        if data.count >= 12 {
            let brand = String(decoding: data.subdata(in: 4..<12), as: UTF8.self)
            if brand == "ftypheic" || brand == "ftypheix" || brand == "ftypmif1" || brand == "ftypmsf1" {
                return "heic"
            }
        }
        return "jpg"
    }
}
