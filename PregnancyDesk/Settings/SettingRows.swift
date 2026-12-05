//
//  SettingRows.swift
//  PregnancyDesk
//
//  设置页复用的行组件：数值输入行、导航行、开关行。
//  数值输入在结束编辑时统一收敛到合法区间，输入过程中不打断用户。
//

import SwiftUI

struct NumericSettingRow: View {

    let title: String
    let unit: String
    let value: Int
    let range: ClosedRange<Int>
    let onCommit: (Int) -> Void

    @State private var text: String
    @FocusState private var isFocused: Bool

    init(title: String, unit: String, value: Int, range: ClosedRange<Int>, onCommit: @escaping (Int) -> Void) {
        self.title = title
        self.unit = unit
        self.value = value
        self.range = range
        self.onCommit = onCommit
        _text = State(initialValue: "\(value)")
    }

    var body: some View {
        FormRow(title: title) {
            HStack(spacing: 4) {
                TextField("0", text: $text)
                    .font(Typography.number(.body))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .focused($isFocused)
                    .frame(maxWidth: 100)
                    .onChange(of: text) { _, newValue in
                        let sanitized = NumberInput.sanitize(newValue, allowsDecimal: false)
                        if sanitized != newValue {
                            text = String(sanitized.prefix(5))
                        }
                    }
                    .onChange(of: isFocused) { _, focused in
                        if !focused { commit() }
                    }
                    .onSubmit { commit() }

                Text(unit)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }
        }
        .onChange(of: value) { _, newValue in
            if !isFocused {
                text = "\(newValue)"
            }
        }
    }

    private func commit() {
        let parsed = Int(text.filter { $0.isNumber }) ?? value
        let clamped = min(max(parsed, range.lowerBound), range.upperBound)
        text = "\(clamped)"
        if clamped != value {
            onCommit(clamped)
        }
    }
}

struct NavigationSettingRow: View {

    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)

            Spacer(minLength: 8)

            if let detail {
                Text(detail)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.secondaryText)
        }
        .frame(minHeight: Layout.minimumTap)
        .contentShape(Rectangle())
    }
}

struct SettingSection<Content: View>: View {

    let title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            FormSectionLabel(text: title)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, Layout.cardPadding)
            .padding(.vertical, 6)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Layout.cardCorner, style: .continuous))
            .shadow(color: Layout.cardShadowColor, radius: Layout.cardShadowRadius, y: Layout.cardShadowY)
        }
    }
}

struct RowDivider: View {
    var body: some View {
        Divider().overlay(Palette.divider)
    }
}
