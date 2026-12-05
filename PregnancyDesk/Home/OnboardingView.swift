//
//  OnboardingView.swift
//  PregnancyDesk
//
//  首次启动引导（需求文档 10.1）：必须填写至少一个日期才能进入首页。
//  两个都填时以最后修改的为准，偏差超过 7 天保存后轻提示一次。
//

import SwiftData
import SwiftUI

struct OnboardingView: View {

    @Environment(\.modelContext) private var context

    @State private var lmpDate: Date?
    @State private var eddDate: Date?
    @State private var lastEdited: DateInputField = .lmp
    @State private var errorMessage: String?
    @State private var isSaving = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.cardSpacing) {
                header

                VStack(spacing: 4) {
                    DateFieldRow(
                        title: Strings.Onboarding.lmpLabel,
                        date: lmpDate,
                        range: Date.distantPast...DateUtils.startOfDay(Date())
                    ) { newValue in
                        lmpDate = newValue
                        if newValue != nil { lastEdited = .lmp }
                    }

                    Divider().overlay(Palette.divider)

                    DateFieldRow(title: Strings.Onboarding.eddLabel, date: eddDate) { newValue in
                        eddDate = newValue
                        if newValue != nil { lastEdited = .edd }
                    }
                }
                .cardSurface(padding: 0)
                .padding(.horizontal, Layout.pagePadding)

                if let errorMessage {
                    Text(errorMessage)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.primaryText)
                        .padding(.horizontal, Layout.pagePadding)
                }

                Text(Strings.Onboarding.tip)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.horizontal, Layout.pagePadding)

                Spacer(minLength: 12)

                Button(action: save) {
                    Text(Strings.Onboarding.start)
                        .font(Typography.font(.cardTitle))
                        .foregroundStyle(Palette.primaryText)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Palette.pink, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(isSaving)
                .padding(.horizontal, Layout.pagePadding)

                Text(Strings.Onboarding.privacy)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 24)
            }
            .padding(.top, 32)
        }
        .background(Palette.background.ignoresSafeArea())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Onboarding.title)
                .font(Typography.font(.largeTitle))
                .foregroundStyle(Palette.primaryText)
            Text(Strings.Onboarding.subtitle)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Layout.pagePadding)
    }

    private func save() {
        errorMessage = nil
        do {
            let resolved = try DateInputResolver.resolve(
                lmp: lmpDate,
                edd: eddDate,
                lastEdited: lastEdited,
                today: Date()
            )

            isSaving = true
            let profile = UserProfile(lmpDate: resolved.lmp, eddDate: resolved.edd)
            context.insert(profile)
            AppDataSeeder.seedIfNeeded(context: context, profile: profile)
            try context.save()

            if resolved.didConflict {
                ToastQueue.enqueue(Strings.Gestation.conflictResolved)
            }
            WidgetSnapshotWriter.refresh(context: context)
            Haptics.success()
        } catch let error as DateInputError {
            errorMessage = error.message
            isSaving = false
        } catch {
            errorMessage = Strings.Common.retry
            isSaving = false
        }
    }
}
