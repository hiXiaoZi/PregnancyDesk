//
//  ReportCardView.swift
//  PregnancyDesk
//
//  首页「报告单」卡片（需求文档 7.8）：最近 3 张缩略图、空状态、直接导入。
//

import SwiftUI

struct ReportCardView: View {

    let reports: [Report]
    let onOpenArchive: () -> Void
    let onSelect: (Report) -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: Strings.Home.reportCardTitle,
                trailingText: Strings.Common.seeAll,
                trailingAction: onOpenArchive
            )

            if reports.isEmpty {
                Button(action: onAdd) {
                    EmptyStateView(text: Strings.Home.reportEmpty, showsDashedAdd: true)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(reports, id: \.uid) { report in
                            Button {
                                onSelect(report)
                            } label: {
                                thumbnailCell(for: report)
                            }
                            .buttonStyle(.plain)
                        }

                        Button(action: onAdd) {
                            addTile
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }
        }
        .cardSurface()
    }

    private func thumbnailCell(for report: Report) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncThumbnail(fileName: report.fileName, maxPixel: 240, cornerRadius: 12)
                .frame(width: 96, height: 120)

            Text(DateUtils.Text.monthDay(report.date))
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            Text(report.name)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.primaryText)
                .lineLimit(1)
                .frame(width: 96, alignment: .leading)
        }
    }

    private var addTile: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Palette.divider, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                .frame(width: 96, height: 120)
                .overlay {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Palette.secondaryText)
                }
            Text(Strings.Common.add)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .frame(width: 96, alignment: .leading)
        }
        .frame(minHeight: Layout.minimumTap)
    }
}
