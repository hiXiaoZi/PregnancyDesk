//
//  SettingsView.swift
//  PregnancyDesk
//
//  设置页（需求文档 8.1）：日期、目标与提醒、数据、安全、危险操作五个分组。
//  日期改动会立即联动孕周、倒计时、检查卡状态与问候语；
//  清除全部数据需输入「清除」二字二次确认。
//

import SwiftData
import SwiftUI
import WidgetKit

struct SettingsView: View {

    let profile: UserProfile
    let today: Date

    @Environment(\.modelContext) private var context

    @State private var lmpValue: Date?
    @State private var eddValue: Date?
    @State private var showsClearConfirm = false
    @State private var clearInput = ""
    @State private var toastMessage: String?
    @State private var didLoad = false

    var body: some View {
        ScrollView {
            VStack(spacing: Layout.cardSpacing) {
                if profile.dateRollbackDetected {
                    NoticeBanner(text: Strings.Gestation.dateRolledBack)
                        .padding(.horizontal, Layout.pagePadding)
                }

                dateSection
                targetSection
                dataSection
                securitySection
                dangerSection
                aboutSection
            }
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .navigationTitle(Strings.Settings.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toast($toastMessage)
        .onAppear(perform: loadOnce)
        .alert(Strings.Settings.clearConfirmTitle, isPresented: $showsClearConfirm) {
            TextField(Strings.Settings.clearConfirmPlaceholder, text: $clearInput)
            Button(Strings.Common.cancel, role: .cancel) { clearInput = "" }
            Button(Strings.Settings.clearConfirmButton, role: .destructive) { clearAllData() }
        } message: {
            Text(Strings.Settings.clearConfirmMessage)
        }
    }

    // MARK: - 分组

    private var dateSection: some View {
        SettingSection(title: Strings.Settings.groupDate) {
            DateFieldRow(
                title: Strings.Settings.lmp,
                date: lmpValue,
                range: Date.distantPast...DateUtils.startOfDay(Date())
            ) { newValue in
                applyDates(lmp: newValue, edd: eddValue, lastEdited: .lmp)
            }

            RowDivider()

            DateFieldRow(title: Strings.Settings.edd, date: eddValue) { newValue in
                applyDates(lmp: lmpValue, edd: newValue, lastEdited: .edd)
            }
        }
    }

    private var targetSection: some View {
        SettingSection(title: Strings.Settings.groupTargets) {
            NumericSettingRow(
                title: Strings.Settings.waterGoal,
                unit: Strings.Daily.waterGoalUnit,
                value: profile.waterGoal,
                range: WaterMath.goalRange
            ) { value in
                profile.waterGoal = value
                try? context.save()
                WidgetSnapshotWriter.refresh(context: context, today: today)
            }

            RowDivider()

            NumericSettingRow(
                title: Strings.Shopping.totalBudget,
                unit: "¥",
                value: profile.monthlyBudget,
                range: 0...999_999
            ) { value in
                profile.monthlyBudget = value
                try? context.save()
            }

            RowDivider()

            NavigationLink {
                NotificationSettingsView(profile: profile, today: today)
            } label: {
                NavigationSettingRow(title: Strings.Settings.supplementReminder)
            }
            .buttonStyle(.plain)

            RowDivider()

            NavigationLink {
                NotificationSettingsView(profile: profile, today: today)
            } label: {
                NavigationSettingRow(
                    title: Strings.Settings.checkReminder,
                    detail: Strings.Settings.checkReminderValue
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var dataSection: some View {
        SettingSection(title: Strings.Settings.groupData) {
            NavigationLink {
                ReportArchiveView(profile: profile, today: today)
            } label: {
                NavigationSettingRow(title: Strings.Settings.reportArchive)
            }
            .buttonStyle(.plain)

            RowDivider()

            NavigationLink {
                StatisticsView(profile: profile, today: today)
            } label: {
                NavigationSettingRow(title: Strings.Settings.statistics)
            }
            .buttonStyle(.plain)

            RowDivider()

            NavigationLink {
                EmergencyInfoView(profile: profile)
            } label: {
                NavigationSettingRow(title: Strings.Settings.emergencyCard)
            }
            .buttonStyle(.plain)

            RowDivider()

            NavigationLink {
                ExportPDFView(profile: profile, today: today)
            } label: {
                NavigationSettingRow(title: Strings.Settings.exportPDF)
            }
            .buttonStyle(.plain)
        }
    }

    private var securitySection: some View {
        SettingSection(title: Strings.Settings.groupSecurity) {
            FormRow(title: Strings.Settings.faceIDLock) {
                Toggle("", isOn: Binding(
                    get: { profile.lockEnabled },
                    set: { newValue in
                        if newValue, !PermissionManager.biometricAvailability().isAvailable {
                            toastMessage = Strings.Settings.faceIDUnavailable
                            return
                        }
                        profile.lockEnabled = newValue
                        try? context.save()
                    }
                ))
                .labelsHidden()
                .tint(Palette.pink)
            }
        }
    }

    private var dangerSection: some View {
        SettingSection(title: Strings.Settings.groupDanger) {
            Button {
                clearInput = ""
                showsClearConfirm = true
            } label: {
                Text(Strings.Settings.clearAll)
                    .font(Typography.font(.body))
                    .foregroundStyle(Color.red)
                    .frame(maxWidth: .infinity, minHeight: Layout.minimumTap, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var aboutSection: some View {
        VStack(spacing: 6) {
            Text("\(Strings.Settings.version) \(appVersion)")
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            Text(Strings.Disclaimer.body)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Layout.pagePadding)
        .padding(.top, 4)
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    // MARK: - 行为

    private func loadOnce() {
        guard !didLoad else { return }
        didLoad = true
        lmpValue = profile.lmpDate
        eddValue = profile.eddDate
    }

    private func applyDates(lmp: Date?, edd: Date?, lastEdited: DateInputField) {
        do {
            let resolved = try DateInputResolver.resolve(
                lmp: lmp,
                edd: edd,
                lastEdited: lastEdited,
                today: Date()
            )
            profile.lmpDate = resolved.lmp
            profile.eddDate = resolved.edd
            try? context.save()

            lmpValue = resolved.lmp
            eddValue = resolved.edd

            AppDataSeeder.reschedule(context: context, profile: profile)
            WidgetSnapshotWriter.refresh(context: context, today: today)

            if resolved.didConflict {
                toastMessage = Strings.Gestation.conflictResolved
            }
        } catch let error as DateInputError {
            toastMessage = error.message
            lmpValue = profile.lmpDate
            eddValue = profile.eddDate
        } catch {
            toastMessage = Strings.Common.retry
        }
    }

    /// 清除全部数据：先校验输入，再删库、删文件、清共享快照。
    private func clearAllData() {
        let keyword = clearInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard keyword == Strings.Settings.clearConfirmKeyword else {
            toastMessage = Strings.Settings.clearConfirmPlaceholder
            return
        }

        deleteAll(CheckItem.self)
        deleteAll(DailyTask.self)
        deleteAll(DailyTemplate.self)
        deleteAll(HealthRecord.self)
        deleteAll(Report.self)
        deleteAll(ShoppingItem.self)
        deleteAll(UserProfile.self)
        try? context.save()

        ReportStore.deleteAllFiles()
        AvatarStore.deleteAll()
        ImageCache.shared.removeAll()
        WidgetSharedStore.clear()
        NotificationScheduler.cancelAll()
        WidgetCenter.shared.reloadAllTimelines()

        clearInput = ""
        clearAllDefaults()
    }

    private func deleteAll<T: PersistentModel>(_ type: T.Type) {
        let descriptor = FetchDescriptor<T>()
        let items = (try? context.fetch(descriptor)) ?? []
        for item in items {
            context.delete(item)
        }
    }

    private func clearAllDefaults() {
        UserDefaults.standard.removeObject(forKey: "did.show.faceid.warning")
        UserDefaults.standard.removeObject(forKey: "pending.toast")
    }
}
