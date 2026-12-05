//
//  WaterTotalSheet.swift
//  PregnancyDesk
//
//  手动输入当日喝水总量（需求文档 7.5）。只接受整数，范围 0–4000ml。
//

import SwiftUI

struct WaterTotalSheet: View {

    let goal: Int
    let currentValue: Int
    let onSave: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(goal: Int, currentValue: Int, onSave: @escaping (Int) -> Void) {
        self.goal = goal
        self.currentValue = currentValue
        self.onSave = onSave
        _text = State(initialValue: currentValue > 0 ? "\(currentValue)" : "")
    }

    private var parsedValue: Int? {
        Int(text.filter { $0.isNumber })
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(Strings.Daily.waterInputTitle)
                    .font(Typography.font(.cardTitle))
                    .foregroundStyle(Palette.primaryText)

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    TextField("0", text: $text)
                        .font(Typography.number(.largeTitle))
                        .foregroundStyle(Palette.primaryText)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .frame(minHeight: 56)
                        .onChange(of: text) { _, newValue in
                            let sanitized = NumberInput.sanitize(newValue, allowsDecimal: false)
                            if sanitized != newValue {
                                text = String(sanitized.prefix(4))
                            }
                        }

                    Text(Strings.Home.waterUnit)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.secondaryText)
                }
                .padding(12)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                Text("\(Strings.Daily.waterRange)　\(Strings.Daily.waterGoal) \(goal) \(Strings.Daily.waterGoalUnit)")
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)

                Spacer(minLength: 0)

                Button {
                    onSave(min(parsedValue ?? 0, WaterMath.intakeUpperBound))
                    dismiss()
                } label: {
                    Text(Strings.Common.save)
                        .font(Typography.font(.cardTitle))
                        .foregroundStyle(Palette.primaryText)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Palette.pink, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(Layout.pagePadding)
            .background(Palette.background)
            .navigationTitle(Strings.Daily.water)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.cancel) { dismiss() }
                }
            }
        }
        .presentationDetents([.height(380)])
    }
}
