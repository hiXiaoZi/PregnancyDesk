//
//  HealthCardView.swift
//  PregnancyDesk
//
//  首页「健康」卡片（需求文档 7.6）：当日概要或空状态，点击进入记录页。
//

import SwiftUI

struct HealthCardView: View {

    let record: HealthRecord?
    var onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                Text(Strings.Home.healthCardTitle)
                    .font(Typography.font(.cardTitle))
                    .foregroundStyle(Palette.primaryText)

                Spacer(minLength: 8)

                Button(action: onTap) {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Palette.secondaryText)
                        .frame(width: Layout.minimumTap, height: Layout.minimumTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Strings.Health.title)
            }

            if let record, record.hasAnyContent {
                summary(for: record)
            } else {
                Button(action: onTap) {
                    EmptyStateView(text: Strings.Home.healthEmpty, systemImage: "heart.text.square")
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .cardSurface()
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }

    private func summary(for record: HealthRecord) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(
                columns: [GridItem(.flexible(), alignment: .topLeading), GridItem(.flexible(), alignment: .topLeading)],
                spacing: 10
            ) {
                metric(
                    title: Strings.Health.temperature,
                    value: record.temperature.map { String(format: "%.1f%@", $0, Strings.Health.temperatureUnit) }
                        ?? Strings.Common.notFilled
                )
                metric(
                    title: Strings.Health.weight,
                    value: record.weight.map { String(format: "%.1f%@", $0, Strings.Health.weightUnit) }
                        ?? Strings.Common.notFilled
                )
                metric(title: Strings.Health.bowel, value: record.bowel?.title ?? Strings.Common.notFilled)
                metric(title: Strings.Health.mood, value: record.mood?.emoji ?? Strings.Common.notFilled)
            }

            HStack(spacing: 8) {
                Text(Strings.Health.supplements)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)

                Text("\(record.supplements.count) / \(SupplementCatalog.presets.count)")
                    .font(Typography.number(.caption))
                    .foregroundStyle(Palette.primaryText)
            }

            if !record.symptoms.isEmpty {
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(record.symptoms, id: \.self) { symptom in
                        Text(symptom)
                            .font(Typography.font(.caption))
                            .foregroundStyle(Palette.primaryText)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Palette.pink.opacity(0.35), in: Capsule())
                    }
                }
            }
        }
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
            Text(value)
                .font(Typography.number(.body))
                .foregroundStyle(Palette.primaryText)
        }
    }
}
