//
//  DailyManageView.swift
//  PregnancyDesk
//
//  管理打卡项目（需求文档 7.5）：预置项可隐藏不可删，自定义项可删除；
//  自定义新增需先选类型（运动/护理）。
//

import SwiftData
import SwiftUI

struct DailyManageView: View {

    let profile: UserProfile
    let date: Date

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Query(sort: [SortDescriptor(\DailyTemplate.sortIndex)]) private var templates: [DailyTemplate]

    @State private var newName = ""
    @State private var newType: DailyTaskType = .move
    @State private var pendingDelete: DailyTemplate?

    private var groupedTypes: [DailyTaskType] { [.move, .care] }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Layout.cardSpacing) {
                    addCard
                    ForEach(groupedTypes, id: \.rawValue) { type in
                        groupCard(type)
                    }
                }
                .padding(.horizontal, Layout.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background)
            .navigationTitle(Strings.Daily.manageTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.Common.done) { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .alert(Strings.Daily.deleteCustomTitle, isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            )) {
                Button(Strings.Common.cancel, role: .cancel) { pendingDelete = nil }
                Button(Strings.Common.delete, role: .destructive) {
                    if let template = pendingDelete {
                        DailyService.deleteCustomTemplate(template, context: context)
                    }
                    pendingDelete = nil
                }
            } message: {
                Text(Strings.Daily.deleteCustomMessage)
            }
        }
    }

    private var addCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Daily.addCustom)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            HStack(spacing: 8) {
                ForEach([DailyTaskType.move, DailyTaskType.care], id: \.rawValue) { type in
                    TagChip(title: type.title, isSelected: newType == type) {
                        newType = type
                    }
                }
            }

            HStack(spacing: 8) {
                TextField(Strings.Daily.customNamePlaceholder, text: $newName)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .padding(10)
                    .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .onChange(of: newName) { _, newValue in
                        if newValue.count > 20 {
                            newName = String(newValue.prefix(20))
                        }
                    }

                Button {
                    addCustom()
                } label: {
                    Text(Strings.Common.add)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.primaryText)
                        .padding(.horizontal, 16)
                        .frame(minHeight: Layout.minimumTap)
                        .background(Palette.pink.opacity(0.55), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .cardSurface()
    }

    private func groupCard(_ type: DailyTaskType) -> some View {
        let rows = templates
            .filter { $0.type == type && !$0.isHidden }
            .sorted { $0.sortIndex < $1.sortIndex }

        let hiddenRows = templates
            .filter { $0.type == type && $0.isHidden }
            .sorted { $0.sortIndex < $1.sortIndex }

        return VStack(alignment: .leading, spacing: 4) {
            Text(type.title)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)
                .padding(.bottom, 4)

            ForEach(rows, id: \.templateKey) { template in
                row(template)
                Divider().overlay(Palette.divider)
            }

            ForEach(hiddenRows, id: \.templateKey) { template in
                row(template)
                Divider().overlay(Palette.divider)
            }

            Text(Strings.Daily.presetCannotDelete)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .padding(.top, 6)
        }
        .cardSurface()
    }

    private func row(_ template: DailyTemplate) -> some View {
        HStack(spacing: 10) {
            Text(template.name)
                .font(Typography.font(.body))
                .foregroundStyle(template.isHidden ? Palette.secondaryText : Palette.primaryText)

            Spacer(minLength: 8)

            if template.isCustom {
                Button {
                    pendingDelete = template
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.secondaryText)
                        .frame(width: Layout.minimumTap, height: Layout.minimumTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(Strings.Common.delete)\(template.name)")
            } else {
                Button {
                    DailyService.setHidden(!template.isHidden, template: template, date: date, context: context)
                } label: {
                    Text(template.isHidden ? Strings.Daily.unhide : Strings.Daily.hide)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                        .padding(.horizontal, 10)
                        .frame(minHeight: Layout.minimumTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(minHeight: Layout.minimumTap)
    }

    private func addCustom() {
        DailyService.addCustomTemplate(
            type: newType,
            name: newName,
            templates: templates,
            date: date,
            context: context
        )
        newName = ""
        Haptics.impact()
    }
}
