//
//  CheckListView.swift
//  PregnancyDesk
//
//  产检清单页（需求文档 7.3）：竖向时间轴、必做 10 组、
//  底部折叠的「按医嘱加做」分组（可勾选启用、可新增自定义项）。
//  顶部常驻「时间为常规参考，请以医生安排为准」，底部固定免责小字。
//

import SwiftData
import SwiftUI

struct CheckListView: View {

    let profile: UserProfile
    let today: Date

    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\CheckItem.sortIndex)]) private var items: [CheckItem]

    @State private var showsOptional = false
    @State private var showsAddCustom = false
    @State private var newCustomName = ""
    @State private var pendingDelete: CheckItem?

    private var timelineItems: [CheckItem] {
        items
            .filter { $0.isVisibleInPlan }
            .filter { !$0.isOptional || $0.isEnabled }
            .sorted { $0.sortIndex < $1.sortIndex }
    }

    private var optionalItems: [CheckItem] {
        items
            .filter(\.isOptional)
            .sorted { $0.sortIndex < $1.sortIndex }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.cardSpacing) {
                Text(Strings.Disclaimer.checkScheduleHint)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Layout.pagePadding)

                timeline

                optionalSection
            }
            .padding(.top, 8)
            .padding(.bottom, Layout.cardSpacing)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) {
            DisclaimerFooter()
                .background(Palette.background.opacity(0.96))
        }
        .navigationTitle(Strings.Check.listTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .alert(Strings.Check.addCustom, isPresented: $showsAddCustom) {
            TextField(Strings.Check.customNamePlaceholder, text: $newCustomName)
            Button(Strings.Common.cancel, role: .cancel) { newCustomName = "" }
            Button(Strings.Common.add) { addCustomCheck() }
        }
        .alert(Strings.Check.deleteCustomTitle, isPresented: Binding(
            get: { pendingDelete != nil },
            set: { if !$0 { pendingDelete = nil } }
        )) {
            Button(Strings.Common.cancel, role: .cancel) { pendingDelete = nil }
            Button(Strings.Common.delete, role: .destructive) {
                if let target = pendingDelete {
                    context.delete(target)
                    try? context.save()
                }
                pendingDelete = nil
            }
        } message: {
            Text(Strings.Check.deleteCustomMessage)
        }
    }

    // MARK: - 时间轴

    private var timeline: some View {
        VStack(spacing: 0) {
            ForEach(Array(timelineItems.enumerated()), id: \.element.uid) { index, item in
                NavigationLink(value: HomeRoute.checkDetail(item.uid)) {
                    timelineRow(
                        item: item,
                        isFirst: index == 0,
                        isLast: index == timelineItems.count - 1
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Layout.pagePadding)
    }

    private func timelineRow(item: CheckItem, isFirst: Bool, isLast: Bool) -> some View {
        let status = item.status(on: today)

        return HStack(alignment: .top, spacing: 12) {
            TimelineMarker(isDone: status == .done, isFirst: isFirst, isLast: isLast)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.weeksLabel)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)

                Text(item.name)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .fixedSize(horizontal: false, vertical: true)

                if !item.detail.isEmpty {
                    Text(item.detail)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let actualDate = item.actualDate {
                    Text("\(Strings.Check.actualDate) \(DateUtils.Text.monthDayWeekday(actualDate))")
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                }
            }
            .padding(.bottom, 16)

            Spacer(minLength: 6)

            Text(status.title)
                .font(Typography.font(.caption))
                .foregroundStyle(status == .pending ? Palette.primaryText : Palette.secondaryText)
                .padding(.top, 16)
        }
        .frame(minHeight: Layout.minimumTap)
        .contentShape(Rectangle())
    }

    // MARK: - 按医嘱加做

    private var optionalSection: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showsOptional.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Text(Strings.Check.optionalSection)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.primaryText)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .rotationEffect(.degrees(showsOptional ? 0 : -90))

                    Spacer(minLength: 6)

                    Text("\(optionalItems.filter(\.isEnabled).count) / \(optionalItems.count)")
                        .font(Typography.number(.caption))
                        .foregroundStyle(Palette.secondaryText)
                }
                .frame(minHeight: Layout.minimumTap)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Layout.pagePadding)

            if showsOptional {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Strings.Check.optionalHint)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                        .padding(.bottom, 6)

                    ForEach(optionalItems, id: \.uid) { item in
                        optionalRow(item)
                        Divider().overlay(Palette.divider)
                    }

                    Button {
                        newCustomName = ""
                        showsAddCustom = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "plus")
                            Text(Strings.Check.addCustom)
                        }
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.primaryText)
                        .frame(maxWidth: .infinity, minHeight: Layout.minimumTap, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Layout.cardPadding)
                .padding(.vertical, 10)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Layout.cardCorner, style: .continuous))
                .padding(.horizontal, Layout.pagePadding)
                .transition(.opacity)
            }
        }
    }

    private func optionalRow(_ item: CheckItem) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                Text(item.weeksLabel)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }

            Spacer(minLength: 8)

            if item.isCustom {
                Button {
                    pendingDelete = item
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.secondaryText)
                        .frame(width: Layout.minimumTap, height: Layout.minimumTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(Strings.Common.delete)\(item.name)")
            }

            Toggle("", isOn: Binding(
                get: { item.isEnabled },
                set: { newValue in
                    item.isEnabled = newValue
                    try? context.save()
                }
            ))
            .labelsHidden()
            .tint(Palette.pink)
        }
        .frame(minHeight: Layout.minimumTap)
    }

    private func addCustomCheck() {
        let name = newCustomName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        let weeks = profile.gestationalAge(on: today).weeks
        let nextIndex = (items.map(\.sortIndex).max() ?? 0) + 1

        let item = CheckItem(
            planKey: "",
            name: name,
            weeksLabel: "\(weeks) 周",
            weekStart: weeks,
            weekEnd: weeks,
            suggestedDate: today,
            isOptional: true,
            isEnabled: true,
            isCustom: true,
            sortIndex: nextIndex,
            detail: ""
        )
        context.insert(item)
        try? context.save()
        newCustomName = ""
    }
}

// MARK: - 时间轴圆点

struct TimelineMarker: View {
    let isDone: Bool
    let isFirst: Bool
    let isLast: Bool

    private var lineColor: Color { Palette.pink.opacity(0.45) }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(isFirst ? Color.clear : lineColor)
                .frame(width: 2, height: 16)

            ZStack {
                if isDone {
                    Circle()
                        .fill(Palette.pink)
                        .overlay {
                            Image(systemName: "checkmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(Palette.primaryText)
                        }
                } else {
                    Circle()
                        .strokeBorder(Palette.secondaryText.opacity(0.5), lineWidth: 1.5)
                        .background(Circle().fill(Palette.background))
                }
            }
            .frame(width: 16, height: 16)

            Rectangle()
                .fill(isLast ? Color.clear : lineColor)
                .frame(width: 2)
                .frame(maxHeight: .infinity)
        }
        .frame(width: 24)
        .frame(maxHeight: .infinity)
    }
}
