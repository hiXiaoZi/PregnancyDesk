//
//  CheckCardView.swift
//  PregnancyDesk
//
//  首页「检查」卡片（需求文档 7.2）：本周该做、三态标签、下次产检摘要。
//

import SwiftUI

struct CheckCardView: View {

    /// 本周该做；没有时退回最近的未完成项。
    let items: [CheckItem]
    let nextCheck: CheckItem?
    let today: Date
    let showsThisWeekLabel: Bool

    var onOpenList: () -> Void
    var onSelect: (CheckItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: Strings.Home.checkCardTitle,
                trailingText: Strings.Common.seeAll,
                trailingAction: onOpenList
            )

            if items.isEmpty {
                EmptyStateView(text: Strings.Home.noCheckThisWeek, systemImage: "calendar")
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    if showsThisWeekLabel {
                        Text(Strings.Home.thisWeek)
                            .font(Typography.font(.caption))
                            .foregroundStyle(Palette.secondaryText)
                    }

                    ForEach(items, id: \.uid) { item in
                        Button {
                            onSelect(item)
                        } label: {
                            row(for: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Divider().overlay(Palette.divider)

            Text(nextCheckText)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardSurface()
    }

    private var nextCheckText: String {
        guard let nextCheck else { return Strings.Home.noUpcomingCheck }
        let date = DateUtils.Text.monthDayWeekday(nextCheck.suggestedDate)
        return "\(Strings.Home.nextCheck) \(date)"
    }

    private func row(for item: CheckItem) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text("建议 \(item.weeksLabel) · \(DateUtils.Text.monthDay(item.suggestedDate))")
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }

            Spacer(minLength: 8)

            StatusBadge(status: item.status(on: today))
        }
        .frame(minHeight: Layout.minimumTap)
        .contentShape(Rectangle())
    }
}
