//
//  ShoppingCategoryDetailView.swift
//  PregnancyDesk
//
//  购物分类详情（需求文档 7.12）：已买条目沉底并置灰，
//  未买按优先级排序；新增与编辑走同一表单；删除需二次确认。
//

import SwiftData
import SwiftUI

struct ShoppingCategoryDetailView: View {

    let category: ShoppingCategory
    let profile: UserProfile
    let today: Date

    @Environment(\.modelContext) private var context
    @Query private var allItems: [ShoppingItem]

    @State private var editing: ShoppingItem?
    @State private var isAdding = false
    @State private var pendingDelete: ShoppingItem?

    private var items: [ShoppingItem] {
        allItems
            .filter { $0.category == category }
            .sorted { lhs, rhs in
                if lhs.isBought != rhs.isBought { return !lhs.isBought }
                if lhs.priority.rank != rhs.priority.rank { return lhs.priority.rank < rhs.priority.rank }
                return lhs.createdAt > rhs.createdAt
            }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if items.isEmpty {
                    EmptyStateView(text: Strings.Shopping.categoryEmpty, showsDashedAdd: true)
                        .padding(.top, 40)
                } else {
                    ForEach(items, id: \.uid) { item in
                        row(for: item)
                    }
                }
            }
            .padding(.horizontal, Layout.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isAdding = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(Strings.Shopping.addTitle)
            }
        }
        .sheet(isPresented: $isAdding) {
            ShoppingItemEditor(category: category, existing: nil)
        }
        .sheet(item: $editing) { item in
            ShoppingItemEditor(category: category, existing: item)
        }
        .alert(Strings.Shopping.deleteTitle, isPresented: Binding(
            get: { pendingDelete != nil },
            set: { if !$0 { pendingDelete = nil } }
        )) {
            Button(Strings.Common.cancel, role: .cancel) { pendingDelete = nil }
            Button(Strings.Common.delete, role: .destructive) {
                if let item = pendingDelete {
                    context.delete(item)
                    try? context.save()
                }
                pendingDelete = nil
            }
        } message: {
            Text(Strings.Shopping.deleteMessage)
        }
    }

    private func row(for item: ShoppingItem) -> some View {
        HStack(spacing: 12) {
            Button {
                item.setBought(!item.isBought, on: today)
                try? context.save()
                Haptics.impact()
            } label: {
                Image(systemName: item.isBought ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(item.isBought ? Palette.pink : Palette.secondaryText.opacity(0.6))
                    .frame(width: Layout.minimumTap, height: Layout.minimumTap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.isBought ? Strings.Shopping.markUnbought : Strings.Shopping.markBought)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(Typography.font(.body))
                    .foregroundStyle(item.isBought ? Palette.secondaryText : Palette.primaryText)
                    .strikethrough(item.isBought, color: Palette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    if item.budget > 0 {
                        Text("¥\(item.budget)")
                            .font(Typography.number(.caption))
                            .foregroundStyle(Palette.secondaryText)
                    }
                    Text(item.priority.title + "优先级")
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                }

                if !item.note.isEmpty {
                    Text(item.note)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 6)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.secondaryText.opacity(item.isBought ? 0.4 : 1))
        }
        .padding(10)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Layout.cardCorner, style: .continuous))
        .shadow(color: Layout.cardShadowColor, radius: Layout.cardShadowRadius, y: Layout.cardShadowY)
        .opacity(item.isBought ? 0.6 : 1)
        .contentShape(Rectangle())
        .onTapGesture { editing = item }
        .contextMenu {
            Button {
                item.setBought(!item.isBought, on: today)
                try? context.save()
            } label: {
                Label(
                    item.isBought ? Strings.Shopping.markUnbought : Strings.Shopping.markBought,
                    systemImage: item.isBought ? "arrow.uturn.backward" : "checkmark"
                )
            }
            Button(role: .destructive) {
                pendingDelete = item
            } label: {
                Label(Strings.Common.delete, systemImage: "trash")
            }
        }
    }
}
