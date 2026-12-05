//
//  PDFExporter.swift
//  PregnancyDesk
//
//  PDF 导出（需求文档 8.4 / 10.4）：A4 纵向，包含检查记录、健康记录摘要与
//  报告单图片；渲染在后台进行并回报进度，支持随时取消；产物只写入临时目录，
//  交给系统分享面板，不自行上传。
//

import Foundation
import UIKit

enum PDFExporter {

    /// 线程安全的取消标记：渲染在后台线程，取消由界面线程触发。
    final class CancellationFlag: @unchecked Sendable {
        private let lock = NSLock()
        private var cancelled = false

        func cancel() {
            lock.lock()
            cancelled = true
            lock.unlock()
        }

        var isCancelled: Bool {
            lock.lock()
            defer { lock.unlock() }
            return cancelled
        }
    }

    /// 把进度回调包成 Sendable，避免后台渲染线程捕获非 Sendable 闭包。
    final class CallbackBox: @unchecked Sendable {
        private let handler: (Double) -> Void

        init(_ handler: @escaping (Double) -> Void) {
            self.handler = handler
        }

        func call(_ value: Double) {
            handler(value)
        }
    }

    struct ReportImage {
        let name: String
        let dateText: String
        let fileName: String
    }

    struct Section {
        let title: String
        let lines: [String]
    }

    struct Content {
        var title: String
        var headerLines: [String]
        var sections: [Section]
        var images: [ReportImage]
        var disclaimer: String
    }

    enum ExportError: LocalizedError {
        case empty
        case renderFailed

        var errorDescription: String? {
            switch self {
            case .empty: return Strings.Export.noData
            case .renderFailed: return Strings.Export.failed
            }
        }
    }

    static let pageSize = CGSize(width: 595, height: 842)
    static let margin: CGFloat = 40

    /// 渲染 PDF 并返回临时文件地址。进度范围 0…1。
    static func render(
        _ content: Content,
        progress: @escaping (Double) -> Void = { _ in },
        isCancelled: @escaping () -> Bool = { false }
    ) throws -> URL {
        let textBlockCount = content.sections.reduce(content.headerLines.count + 1) { $0 + $1.lines.count + 1 }
        let totalSteps = max(textBlockCount + content.images.count, 1)

        if content.headerLines.isEmpty && content.sections.allSatisfy({ $0.lines.isEmpty }) && content.images.isEmpty {
            throw ExportError.empty
        }

        let pageRect = CGRect(origin: .zero, size: pageSize)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        var completedSteps = 0
        let data = renderer.pdfData { context in
            let writer = Writer(context: context, pageRect: pageRect, disclaimer: content.disclaimer)
            writer.beginPage()
            writer.drawTitle(content.title)

            for line in content.headerLines {
                guard !isCancelled() else { return }
                writer.drawBody(line)
                completedSteps += 1
                progress(min(Double(completedSteps) / Double(totalSteps), 1))
            }

            for section in content.sections where !section.lines.isEmpty {
                guard !isCancelled() else { return }
                writer.drawHeading(section.title)
                completedSteps += 1
                for line in section.lines {
                    guard !isCancelled() else { return }
                    writer.drawBody(line)
                    completedSteps += 1
                    progress(min(Double(completedSteps) / Double(totalSteps), 1))
                }
            }

            for image in content.images {
                guard !isCancelled() else { return }
                writer.drawImagePage(image)
                completedSteps += 1
                progress(min(Double(completedSteps) / Double(totalSteps), 1))
            }

            writer.finishPage()
        }

        guard !isCancelled() else { throw CancellationError() }

        let fileName = "孕期记录-\(DateUtils.dayKey(for: Date())).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: [.atomic])
        } catch {
            throw ExportError.renderFailed
        }
        progress(1)
        return url
    }

    // MARK: - 页面写入

    private final class Writer {

        private let context: UIGraphicsPDFRendererContext
        private let pageRect: CGRect
        private let disclaimer: String

        private let titleFont = UIFont.systemFont(ofSize: 20, weight: .semibold)
        private let headingFont = UIFont.systemFont(ofSize: 13, weight: .semibold)
        private let bodyFont = UIFont.systemFont(ofSize: 11, weight: .regular)
        private let footerFont = UIFont.systemFont(ofSize: 8, weight: .regular)

        private let primaryColor = UIColor(hex: 0x3D3A3A)
        private let secondaryColor = UIColor(hex: 0x8A8580)
        private let accentColor = UIColor(hex: 0xE7AEB8)

        private var y: CGFloat = margin
        private var pageIndex = 1

        private var contentBottom: CGFloat { pageRect.height - margin - 18 }
        private var contentWidth: CGFloat { pageRect.width - margin * 2 }

        init(context: UIGraphicsPDFRendererContext, pageRect: CGRect, disclaimer: String) {
            self.context = context
            self.pageRect = pageRect
            self.disclaimer = disclaimer
        }

        func beginPage() {
            context.beginPage()
            y = margin
        }

        func finishPage() {
            let footerRect = CGRect(x: margin, y: pageRect.height - margin - 14, width: contentWidth, height: 14)
            let footer = "\(disclaimer)    第 \(pageIndex) 页"
            footer.draw(
                in: footerRect,
                withAttributes: [
                    .font: footerFont,
                    .foregroundColor: secondaryColor
                ]
            )
        }

        func drawTitle(_ text: String) {
            ensureSpace(34)
            let rect = CGRect(x: margin, y: y, width: contentWidth, height: 30)
            text.draw(in: rect, withAttributes: [.font: titleFont, .foregroundColor: primaryColor])
            y += 30
            UIColor(hex: 0xEFEAE3).setFill()
            UIBezierPath(rect: CGRect(x: margin, y: y, width: contentWidth, height: 1)).fill()
            y += 12
        }

        func drawHeading(_ text: String) {
            ensureSpace(28)
            y += 6
            let rect = CGRect(x: margin, y: y, width: contentWidth, height: 20)
            text.draw(in: rect, withAttributes: [.font: headingFont, .foregroundColor: accentColor])
            y += 22
        }

        func drawBody(_ text: String) {
            guard !text.isEmpty else { return }
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineSpacing = 3
            let attributes: [NSAttributedString.Key: Any] = [
                .font: bodyFont,
                .foregroundColor: primaryColor,
                .paragraphStyle: paragraph
            ]
            let measured = (text as NSString).boundingRect(
                with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attributes,
                context: nil
            )
            let height = ceil(measured.height) + 2
            ensureSpace(height)
            (text as NSString).draw(
                with: CGRect(x: margin, y: y, width: contentWidth, height: height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attributes,
                context: nil
            )
            y += height + 2
        }

        func drawImagePage(_ image: ReportImage) {
            nextPage()
            let caption = "\(image.dateText)　\(image.name)"
            let captionRect = CGRect(x: margin, y: y, width: contentWidth, height: 18)
            caption.draw(in: captionRect, withAttributes: [.font: headingFont, .foregroundColor: primaryColor])
            y += 24

            guard let uiImage = ReportStore.loadImage(fileName: image.fileName) else {
                drawBody(Strings.Report.imageMissing)
                return
            }

            let maxHeight = contentBottom - y
            let scale = min(contentWidth / uiImage.size.width, maxHeight / uiImage.size.height)
            let drawSize = CGSize(width: uiImage.size.width * scale, height: uiImage.size.height * scale)
            let origin = CGPoint(x: margin + (contentWidth - drawSize.width) / 2, y: y)
            uiImage.draw(in: CGRect(origin: origin, size: drawSize))
            y += drawSize.height
        }

        private func ensureSpace(_ height: CGFloat) {
            if y + height > contentBottom {
                nextPage()
            }
        }

        private func nextPage() {
            finishPage()
            pageIndex += 1
            beginPage()
        }
    }
}
