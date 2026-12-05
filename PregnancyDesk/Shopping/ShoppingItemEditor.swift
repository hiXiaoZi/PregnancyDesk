//
//  ShoppingItemEditor.swift
//  PregnancyDesk
//
//  新增/编辑购物条目（需求文档 7.12）：名称必填，其余可空；
//  预算为整数人民币元；删除需二次确认。
//

import SwiftData
import SwiftUI

struct ShoppingItemEditor: View {

    let category: ShoppingCategory
    let existing: ShoppingItem?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name: String
    @State private var selectedCategory: ShoppingCategory
    @State private var budgetText: String
    @State private var priority: ShoppingPriority
    @State private var isBought: Bool
    @State private var imageOrLink: String
    @State private var note: String
    @State private var showsDeleteConfirm = false
    @State private var showsNameError = false

    init(category: ShoppingCategory, existing: ShoppingItem?) {
        self.category = category
        self.existing = existing
        _name = State(initialValue: existing?.name ?? "")
        _selectedCategory = State(initialValue: existing?.category ?? category)
        _budgetText = State(initialValue: existing.map { $0.budget > 0 ? "\($0.budget)" : "" } ?? "")
        _priority = State(initialValue: existing?.priority ?? .medium)
        _isBought = State(initialValue: existing?.isBought ?? false)
        _imageOrLink = State(initialValue: existing?.imageOrLink ?? "")
        _note = State(initialValue: existing?.note ?? "")
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Layout.cardSpacing) {
                    fieldCard
                    extraCard

                    if existing != nil {
                        Button(role: .destructive) {
                            showsDeleteConfirm = true
                        } label: {
                            Text(Strings.Common.delete)
                                .font(Typography.font(.body))
                                .foregroundStyle(Color.red)
                                .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
                                .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Layout.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background)
            .navigationTitle(existing == nil ? Strings.Shopping.addTitle : Strings.Shopping.editTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.Common.save) { save() }
                        .fontWeight(.semibold)
                }
            }
            .alert(Strings.Shopping.deleteTitle, isPresented: $showsDeleteConfirm) {
                Button(Strings.Common.cancel, role: .cancel) {}
                Button(Strings.Common.delete, role: .destructive) {
                    if let existing {
                        context.delete(existing)
                        try? context.save()
                    }
                    dismiss()
                }
            } message: {
                Text(Strings.Shopping.deleteMessage)
            }
        }
    }

    private var fieldCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Strings.Shopping.category)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            TextField(Strings.Shopping.namePlaceholder, text: $name)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
                .padding(10)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: name) { _, newValue in
                    if newValue.count > 40 {
                        name = String(newValue.prefix(40))
                    }
                }

            if showsNameError {
                Text(Strings.Shopping.nameRequired)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText)
            }

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(ShoppingCategory.ordered, id: \.rawValue) { item in
                    TagChip(title: item.title, isSelected: selectedCategory == item) {
                        selectedCategory = item
                    }
                }
            }

            Divider().overlay(Palette.divider)

            FormRow(title: Strings.Shopping.budget) {
                HStack(spacing: 4) {
                    Text("¥")
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.secondaryText)
                    TextField("0", text: $budgetText)
                        .font(Typography.number(.body))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 120)
                        .onChange(of: budgetText) { _, newValue in
                            let sanitized = NumberInput.sanitize(newValue, allowsDecimal: false)
                            if sanitized != newValue {
                                budgetText = String(sanitized.prefix(6))
                            }
                        }
                }
            }

            Divider().overlay(Palette.divider)

            Text(Strings.Shopping.priority)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(ShoppingPriority.ordered, id: \.rawValue) { item in
                    TagChip(title: item.title, isSelected: priority == item) {
                        priority = item
                    }
                }
            }

            Divider().overlay(Palette.divider)

            FormRow(title: Strings.Shopping.isBought) {
                Toggle("", isOn: $isBought)
                    .labelsHidden()
                    .tint(Palette.pink)
            }
        }
        .cardSurface()
    }

    private var extraCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Shopping.imageOrLink)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            TextField(Strings.Shopping.imageOrLinkPlaceholder, text: $imageOrLink)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(10)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: imageOrLink) { _, newValue in
                    if newValue.count > 200 {
                        imageOrLink = String(newValue.prefix(200))
                    }
                }

            Text(Strings.Shopping.note)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            TextEditor(text: $note)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 80)
                .padding(8)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: note) { _, newValue in
                    if newValue.count > 200 {
                        note = String(newValue.prefix(200))
                    }
                }
        }
        .cardSurface()
    }

    private func save() {
        guard !trimmedName.isEmpty else {
            showsNameError = true
            return
        }
        showsNameError = false

        let budget = Int(budgetText.filter { $0.isNumber }) ?? 0

        if let existing {
            existing.name = trimmedName
            existing.category = selectedCategory
            existing.budget = max(budget, 0)
            existing.priority = priority
            existing.imageOrLink = imageOrLink
            existing.note = note
            existing.setBought(isBought, on: Date())
        } else {
            let item = ShoppingItem(
                name: trimmedName,
                category: selectedCategory,
                budget: max(budget, 0),
                priority: priority,
                isBought: isBought,
                imageOrLink: imageOrLink,
                note: note
            )
            context.insert(item)
        }

        try? context.save()
        Haptics.success()
        dismiss()
    }
}
