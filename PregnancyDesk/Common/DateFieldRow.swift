//
//  DateFieldRow.swift
//  PregnancyDesk
//
//  可清空的日期选择行，引导页与设置页共用。
//  「未填写」状态是需求文档 3.2 允许的中间态（只填一个日期时另一个自动推算）。
//

import SwiftUI

struct DateFieldRow: View {

    let title: String
    let date: Date?
    var range: ClosedRange<Date>? = nil
    /// 报告单日期等必填场景可关闭"清除日期"。
    var allowsClear = true
    let onChange: (Date?) -> Void

    @State private var showsPicker = false
    @State private var draft = Date()

    var body: some View {
        Button {
            draft = date ?? defaultDraft
            showsPicker = true
            Haptics.impact()
        } label: {
            FormRow(title: title) {
                HStack(spacing: 6) {
                    Text(date.map { DateUtils.Text.yearMonthDay($0) } ?? Strings.Common.notFilled)
                        .font(Typography.number(.body))
                        .foregroundStyle(date == nil ? Palette.secondaryText : Palette.primaryText)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Palette.secondaryText)
                }
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showsPicker) {
            pickerSheet
                .presentationDetents([.medium, .large])
        }
    }

    private var defaultDraft: Date {
        if let range {
            let today = DateUtils.startOfDay(Date())
            if range.contains(today) { return today }
            return range.lowerBound
        }
        return Date()
    }

    private var pickerSheet: some View {
        NavigationStack {
            VStack {
                DatePicker(
                    Strings.Onboarding.pickerTitle,
                    selection: $draft,
                    in: range ?? Date.distantPast...Date.distantFuture,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
                .environment(\.locale, Locale(identifier: "zh_CN"))

                if allowsClear, date != nil {
                    Button {
                        onChange(nil)
                        showsPicker = false
                    } label: {
                        Text(Strings.Onboarding.clearDate)
                            .font(Typography.font(.body))
                            .foregroundStyle(Palette.secondaryText)
                            .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 0)
            }
            .padding(Layout.pagePadding)
            .background(Palette.background)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.cancel) { showsPicker = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.Common.confirm) {
                        onChange(DateUtils.startOfDay(draft))
                        showsPicker = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
