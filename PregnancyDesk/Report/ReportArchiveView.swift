//
//  ReportArchiveView.swift
//  PregnancyDesk
//
//  报告单归档页（需求文档 7.9）：分类筛选、日期倒序、
//  显示当时孕周、长按删除（二次确认）、超过 500 张分页加载。
//

import SwiftData
import SwiftUI

struct ReportArchiveView: View {

    let profile: UserProfile
    let today: Date

    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Report.date, order: .reverse)]) private var reports: [Report]

    /// nil 表示「全部」。
    @State private var filter: ReportCategory?
    @State private var visibleCount = 60
    @State private var pendingDelete: Report?
    @State private var showsImport = false

    private var filtered: [Report] {
        guard let filter else { return reports }
        return reports.filter { $0.category == filter }
    }

    private var displayed: [Report] {
        Array(filtered.prefix(visibleCount))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Layout.cardSpacing) {
                filterBar

                if filtered.isEmpty {
                    EmptyStateView(text: Strings.Report.empty, showsDashedAdd: true)
                        .padding(.top, 40)
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(displayed, id: \.uid) { report in
                            NavigationLink(value: HomeRoute.reportDetail(report.uid)) {
                                row(for: report)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    pendingDelete = report
                                } label: {
                                    Label(Strings.Common.delete, systemImage: "trash")
                                }
                            }
                            .onAppear {
                                if report.uid == displayed.last?.uid {
                                    visibleCount += 60
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Layout.pagePadding)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, Layout.cardSpacing)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .navigationTitle(Strings.Report.archiveTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showsImport = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(Strings.Report.importTitle)
            }
        }
        .sheet(isPresented: $showsImport) {
            ReportImportSheet(profile: profile) {}
        }
        .alert(Strings.Report.deleteTitle, isPresented: Binding(
            get: { pendingDelete != nil },
            set: { if !$0 { pendingDelete = nil } }
        )) {
            Button(Strings.Common.cancel, role: .cancel) { pendingDelete = nil }
            Button(Strings.Common.delete, role: .destructive) {
                if let report = pendingDelete {
                    ReportService.delete(report, context: context)
                }
                pendingDelete = nil
            }
        } message: {
            Text(Strings.Report.deleteMessage)
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                filterChip(title: ReportCategory.filterAllTitle, category: nil)
                ForEach(ReportCategory.allCases, id: \.rawValue) { category in
                    filterChip(title: category.title, category: category)
                }
            }
            .padding(.horizontal, Layout.pagePadding)
        }
        .scrollIndicators(.hidden)
    }

    private func filterChip(title: String, category: ReportCategory?) -> some View {
        TagChip(title: title, isSelected: filter == category) {
            filter = category
            visibleCount = 60
        }
    }

    private func row(for report: Report) -> some View {
        HStack(spacing: 12) {
            AsyncThumbnail(fileName: report.fileName, maxPixel: 240, cornerRadius: 12)
                .frame(width: 68, height: 88)

            VStack(alignment: .leading, spacing: 4) {
                Text(report.name)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .lineLimit(2)

                Text(DateUtils.Text.monthDayWeekday(report.date))
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)

                Text(PregnancyCalculator.gestationalAge(lmp: profile.lmpDate, today: report.date).label)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }

            Spacer(minLength: 6)

            Text(report.category.title)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Palette.inset, in: Capsule())
        }
        .padding(10)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Layout.cardCorner, style: .continuous))
        .shadow(color: Layout.cardShadowColor, radius: Layout.cardShadowRadius, y: Layout.cardShadowY)
        .contentShape(Rectangle())
    }
}
