//
//  ExportPDFView.swift
//  PregnancyDesk
//
//  导出 PDF（需求文档 8.4 / 10.4）：可选全部、近 7 天、近 30 天或某次产检；
//  内容含检查记录、健康记录摘要与报告单图片；
//  生成过程显示进度并可取消，完成后直接弹出系统分享面板。
//

import SwiftData
import SwiftUI

struct ExportPDFView: View {

    let profile: UserProfile
    let today: Date

    @Query(sort: [SortDescriptor(\CheckItem.sortIndex)]) private var checks: [CheckItem]
    @Query(sort: [SortDescriptor(\HealthRecord.date)]) private var healthRecords: [HealthRecord]
    @Query(sort: [SortDescriptor(\Report.date)]) private var reports: [Report]

    private enum Scope: String, CaseIterable, Identifiable {
        case all
        case recent7
        case recent30
        case singleCheck

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: return Strings.Export.rangeAll
            case .recent7: return Strings.Export.rangeRecent7
            case .recent30: return Strings.Export.rangeRecent30
            case .singleCheck: return Strings.Export.rangeSingleCheck
            }
        }
    }

    @State private var scope: Scope = .all
    @State private var selectedCheckUID: UUID?
    @State private var isExporting = false
    @State private var progress: Double = 0
    @State private var shareURL: URL?
    @State private var showsShare = false
    @State private var toastMessage: String?
    @State private var cancellation = PDFExporter.CancellationFlag()

    var body: some View {
        ScrollView {
            VStack(spacing: Layout.cardSpacing) {
                scopeCard
                if scope == .singleCheck {
                    checkPickerCard
                }
                actionCard
            }
            .padding(.horizontal, Layout.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .navigationTitle(Strings.Export.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toast($toastMessage)
        .sheet(isPresented: $showsShare) {
            if let shareURL {
                ActivityView(items: [shareURL])
            }
        }
    }

    // MARK: - 卡片

    private var scopeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Export.title)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(Scope.allCases) { item in
                    TagChip(title: item.title, isSelected: scope == item) {
                        scope = item
                        if item == .singleCheck, selectedCheckUID == nil {
                            selectedCheckUID = checks.first { $0.isVisibleInPlan }?.uid
                        }
                    }
                }
            }
        }
        .cardSurface()
    }

    private var checkPickerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Export.selectCheck)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            Picker("", selection: $selectedCheckUID) {
                ForEach(checks.filter { $0.isVisibleInPlan }, id: \.uid) { item in
                    Text(item.name).tag(UUID?.some(item.uid))
                }
            }
            .labelsHidden()
            .tint(Palette.secondaryText)
        }
        .cardSurface()
    }

    private var actionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isExporting {
                ProgressView(value: progress)
                    .tint(Palette.pink)
                HStack {
                    Text("\(Strings.Export.generating) \(Int(progress * 100))%")
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                    Spacer()
                    Button(Strings.Common.cancel) {
                        cancellation.cancel()
                    }
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText)
                }
            } else {
                Button {
                    generate()
                } label: {
                    Text(Strings.Export.generate)
                        .font(Typography.font(.cardTitle))
                        .foregroundStyle(Palette.primaryText)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Palette.pink, in: Capsule())
                }
                .buttonStyle(.plain)

                if let shareURL {
                    ShareLink(item: shareURL) {
                        Text(Strings.Report.share)
                            .font(Typography.font(.body))
                            .foregroundStyle(Palette.primaryText)
                            .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
                            .background(Palette.inset, in: Capsule())
                    }
                }
            }

            Text(Strings.Disclaimer.body)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardSurface()
    }

    // MARK: - 生成

    private func generate() {
        let content = buildContent()
        guard !content.sections.allSatisfy({ $0.lines.isEmpty }) || !content.images.isEmpty else {
            toastMessage = Strings.Export.noData
            return
        }

        cancellation = PDFExporter.CancellationFlag()
        let flag = cancellation
        progress = 0
        isExporting = true
        shareURL = nil

        let box = PDFExporter.CallbackBox { value in
            Task { @MainActor in
                progress = value
            }
        }

        Task {
            do {
                let url = try await Task.detached(priority: .userInitiated) {
                    try PDFExporter.render(
                        content,
                        progress: { box.call($0) },
                        isCancelled: { flag.isCancelled }
                    )
                }.value

                isExporting = false
                shareURL = url
                showsShare = true
            } catch is CancellationError {
                isExporting = false
                toastMessage = Strings.Export.cancelled
            } catch let error as PDFExporter.ExportError {
                isExporting = false
                toastMessage = error.errorDescription
            } catch {
                isExporting = false
                toastMessage = Strings.Export.failed
            }
        }
    }

    // MARK: - 内容组装

    private func buildContent() -> PDFExporter.Content {
        let selectedCheck = checks.first { $0.uid == selectedCheckUID }
        let lowerBound: Date? = {
            switch scope {
            case .all, .singleCheck: return nil
            case .recent7: return DateUtils.adding(days: -6, to: today)
            case .recent30: return DateUtils.adding(days: -29, to: today)
            }
        }()

        func includes(_ date: Date) -> Bool {
            guard let lowerBound else { return true }
            return DateUtils.daysBetween(lowerBound, date) >= 0
        }

        let age = profile.gestationalAge(on: today)
        let header = [
            "\(Strings.Settings.edd)：\(DateUtils.Text.yearMonthDay(profile.eddDate))",
            "\(Strings.Statistics.weekAxis)：\(age.label)",
            "生成时间：\(DateUtils.Text.yearMonthDay(today))"
        ]

        let checkItems: [CheckItem] = {
            switch scope {
            case .singleCheck:
                return selectedCheck.map { [$0] } ?? []
            case .all, .recent7, .recent30:
                return checks
                    .filter { $0.isVisibleInPlan && includes($0.suggestedDate) }
                    .sorted { $0.sortIndex < $1.sortIndex }
            }
        }()

        let checkLines = checkItems.map { item -> String in
            let status = item.status(on: today).title
            let actual = item.actualDate.map { DateUtils.Text.monthDay($0) } ?? Strings.Common.notFilled
            return "\(item.weeksLabel)　\(item.name)　\(status)　\(Strings.Check.actualDate)：\(actual)"
        }

        let healthItems: [HealthRecord] = {
            if case .singleCheck = scope { return [] }
            return healthRecords.filter { includes($0.date) }
        }()

        let healthLines = healthItems.map { record -> String in
            var parts: [String] = ["\(DateUtils.Text.monthDay(record.date))（\(PregnancyCalculator.gestationalAge(lmp: profile.lmpDate, today: record.date).label)）"]
            if let temperature = record.temperature {
                parts.append("\(Strings.Health.temperature) \(String(format: "%.1f", temperature))\(Strings.Health.temperatureUnit)")
            }
            if let weight = record.weight {
                parts.append("\(Strings.Health.weight) \(String(format: "%.1f", weight))\(Strings.Health.weightUnit)")
            }
            if let bowel = record.bowel {
                parts.append("\(Strings.Health.bowel) \(bowel.title)")
            }
            if let mood = record.mood {
                parts.append("\(Strings.Health.mood) \(mood.emoji)")
            }
            if !record.symptoms.isEmpty {
                parts.append("\(Strings.Health.symptoms)：\(record.symptoms.joined(separator: "、"))")
            }
            if !record.supplements.isEmpty {
                parts.append("\(Strings.Health.supplements)：\(record.supplements.joined(separator: "、"))")
            }
            return parts.joined(separator: "　")
        }

        let reportItems: [Report] = {
            switch scope {
            case .singleCheck:
                guard let selectedCheck else { return [] }
                return reports.filter { $0.relatedCheckUID == selectedCheck.uid }
            case .all, .recent7, .recent30:
                return reports.filter { includes($0.date) }
            }
        }()

        let images = reportItems.map { report in
            PDFExporter.ReportImage(
                name: report.name,
                dateText: DateUtils.Text.monthDayWeekday(report.date),
                fileName: report.fileName
            )
        }

        return PDFExporter.Content(
            title: Strings.Export.documentTitle,
            headerLines: header,
            sections: [
                PDFExporter.Section(title: Strings.Export.sectionChecks, lines: checkLines),
                PDFExporter.Section(title: Strings.Export.sectionHealth, lines: healthLines),
                PDFExporter.Section(title: Strings.Export.sectionReports, lines: reportItems.map {
                    "\(DateUtils.Text.monthDay($0.date))　\($0.name)　\($0.category.title)"
                })
            ],
            images: images,
            disclaimer: Strings.Disclaimer.body
        )
    }
}
