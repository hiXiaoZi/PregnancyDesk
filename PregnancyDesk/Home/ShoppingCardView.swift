//
//  ShoppingCardView.swift
//  PregnancyDesk
//
//  首页「购物」卡片（需求文档 7.12）：本月已花 / 总预算、五组分类计数。
//  已买条目在分类详情里沉底并置灰，卡片只显示计数。
//

import SwiftUI

struct ShoppingCardView: View {

    let items: [ShoppingItem]
    let monthlyBudget: Int
    let today: Date
    let onOpenCategory: (ShoppingCategory) -> Void

    private var spent: Int {
        ShoppingMath.spentThisMonth(entries: items.map(\.spendEntry), month: today)
    }

    private var isOverBudget: Bool {
        ShoppingMath.isOverBudget(spent: spent, budget: monthlyBudget)
    }

    private var progress: Double {
        ShoppingMath.progress(spent: spent, budget: monthlyBudget)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Strings.Home.shoppingCardTitle)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            budgetBlock

            if items.isEmpty {
                EmptyStateView(text: Strings.Shopping.empty, systemImage: "bag")
            } else {
                VStack(spacing: 2) {
                    ForEach(ShoppingCategory.ordered, id: \.rawValue) { category in
                        Button {
                            onOpenCategory(category)
                        } label: {
                            categoryRow(category)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .cardSurface()
    }

    private var budgetBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(Strings.Shopping.spentThisMonth)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)

                Text("¥\(spent)")
                    .font(Typography.number(.body))
                    .foregroundStyle(isOverBudget ? Palette.warning : Palette.primaryText)

                Spacer(minLength: 6)

                Text("/ \(Strings.Shopping.totalBudget) ¥\(monthlyBudget)")
                    .font(Typography.number(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.inset)
                    Capsule()
                        .fill(isOverBudget ? Palette.warning : Palette.pink)
                        .frame(width: max(proxy.size.width * progress, progress > 0 ? 6 : 0))
                }
            }
            .frame(height: 8)

            if isOverBudget {
                Text(Strings.Shopping.overBudget)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.warning)
            }
        }
    }

    private func categoryRow(_ category: ShoppingCategory) -> some View {
        let group = items.filter { $0.category == category }
        let bought = group.filter(\.isBought).count

        return HStack(spacing: 8) {
            Text(category.title)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)

            Spacer(minLength: 8)

            Text("\(bought) / \(group.count)")
                .font(Typography.number(.caption))
                .foregroundStyle(Palette.secondaryText)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.secondaryText)
        }
        .frame(minHeight: Layout.minimumTap)
        .contentShape(Rectangle())
    }
}
