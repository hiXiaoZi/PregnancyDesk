//
//  ReportEditSheet.swift
//  PregnancyDesk
//
//  编辑报告单信息（需求文档 7.10）：名称、日期、分类、关联产检项、备注。
//

import SwiftData
import SwiftUI

struct ReportEditSheet: View {

    let report: Report
    let profile: UserProfile

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Query(sort: [SortDescriptor(\CheckItem.sortIndex)]) private var checks: [CheckItem]

    @State private var name: String
    @State private var date: Date
    @State private var category: ReportCategory
    @State private var relatedUID: UUID?
    @State private var note: String

    init(report: Report, profile: UserProfile) {
        self.report = report
        self.profile = profile
        _name = State(initialValue: report.name)
        _date = State(initialValue: report.date)
        _category = State(initialValue: report.category)
        _relatedUID = State(initialValue: report.relatedCheckUID)
        _note = State(initialValue: report.note)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Layout.cardSpacing) {
                    fieldCard
                    noteCard
                }
                .padding(.horizontal, Layout.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background)
            .navigationTitle(Strings.Report.editInfo)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.Common.save) { save() }
                        .fontWeight(.semibold)
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var fieldCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Report.name)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            TextField(Strings.Report.namePlaceholder, text: $name)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
                .padding(10)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: name) { _, newValue in
                    if newValue.count > 50 {
                        name = String(newValue.prefix(50))
                    }
                }

            Divider().overlay(Palette.divider)

            DateFieldRow(
                title: Strings.Report.date,
                date: date,
                range: Date.distantPast...DateUtils.startOfDay(Date()),
                allowsClear: false
            ) { newValue in
                date = newValue ?? date
            }

            Divider().overlay(Palette.divider)

            Text(Strings.Report.category)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(ReportCategory.allCases, id: \.rawValue) { item in
                    TagChip(title: item.title, isSelected: category == item) {
                        category = item
                    }
                }
            }

            Divider().overlay(Palette.divider)

            FormRow(title: Strings.Report.relatedCheck) {
                Picker("", selection: $relatedUID) {
                    Text(Strings.Report.importNone).tag(UUID?.none)
                    ForEach(checks.filter { $0.isVisibleInPlan }, id: \.uid) { item in
                        Text(item.name).tag(UUID?.some(item.uid))
                    }
                }
                .labelsHidden()
                .tint(Palette.secondaryText)
            }
        }
        .cardSurface()
    }

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Report.note)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            ZStack(alignment: .topLeading) {
                if note.isEmpty {
                    Text(Strings.Report.notePlaceholder)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.secondaryText.opacity(0.7))
                        .padding(.top, 6)
                        .padding(.leading, 4)
                }
                TextEditor(text: $note)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 100)
                    .onChange(of: note) { _, newValue in
                        if newValue.count > Strings.Check.noteLimit {
                            note = String(newValue.prefix(Strings.Check.noteLimit))
                        }
                    }
            }
            .padding(8)
            .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .cardSurface()
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }
        report.name = trimmedName
        report.date = DateUtils.startOfDay(date)
        report.category = category
        report.relatedCheckUID = relatedUID
        report.note = note
        try? context.save()
        dismiss()
    }
}
