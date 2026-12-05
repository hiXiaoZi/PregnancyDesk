//
//  NotificationSettingsView.swift
//  PregnancyDesk
//
//  提醒设置（需求文档 8.6 / 10.3）：四类本地通知均可单独关闭；
//  补剂提醒可按项开关，并调整早/中/晚三档时间。
//  通知权限被拒时只影响提醒送达，不影响记录。
//

import SwiftData
import SwiftUI
import UserNotifications

struct NotificationSettingsView: View {

    let profile: UserProfile
    let today: Date

    @Environment(\.modelContext) private var context
    @Query private var checks: [CheckItem]

    @State private var settings: ReminderSettings
    @State private var authorization: UNAuthorizationStatus = .notDetermined
    @State private var toastMessage: String?

    init(profile: UserProfile, today: Date) {
        self.profile = profile
        self.today = today
        _settings = State(initialValue: profile.reminderSettings)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Layout.cardSpacing) {
                permissionCard
                checkCard
                waterCard
                supplementCard
                bedtimeCard

                DisclaimerFooter()
            }
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .navigationTitle(Strings.Notification.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toast($toastMessage)
        .task {
            authorization = await PermissionManager.notificationAuthorizationStatus()
        }
    }

    // MARK: - 权限

    private var permissionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: isAuthorized ? "bell.badge" : "bell.slash")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Palette.secondaryText)

                Text(isAuthorized ? Strings.Settings.notificationsOn : Strings.Settings.notificationsOff)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)

                Spacer(minLength: 6)

                if !isAuthorized {
                    Button(Strings.Settings.openSystemSettings) {
                        PermissionManager.openSystemSettings()
                    }
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText)
                }
            }

            if !isAuthorized {
                Text(Strings.Settings.notificationDenied)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .cardSurface()
        .padding(.horizontal, Layout.pagePadding)
    }

    private var isAuthorized: Bool {
        authorization == .authorized || authorization == .provisional
    }

    // MARK: - 四类提醒

    private var checkCard: some View {
        SettingSection(title: Strings.Notification.checkTitle) {
            FormRow(title: Strings.Settings.checkReminder) {
                Toggle("", isOn: Binding(
                    get: { settings.checkEnabled },
                    set: { newValue in update { $0.checkEnabled = newValue } }
                ))
                .labelsHidden()
                .tint(Palette.pink)
            }
            Text(Strings.Settings.checkReminderValue)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .padding(.bottom, 6)
        }
        .padding(.horizontal, Layout.pagePadding)
    }

    private var waterCard: some View {
        SettingSection(title: Strings.Notification.waterTitle) {
            FormRow(title: Strings.Notification.title) {
                Toggle("", isOn: Binding(
                    get: { settings.waterEnabled },
                    set: { newValue in update { $0.waterEnabled = newValue } }
                ))
                .labelsHidden()
                .tint(Palette.pink)
            }
            Text("\(Strings.Notification.waterInterval)　\(Strings.Notification.allowedRange)")
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .padding(.bottom, 6)
        }
        .padding(.horizontal, Layout.pagePadding)
    }

    private var supplementCard: some View {
        SettingSection(title: Strings.Notification.supplementTitle) {
            FormRow(title: Strings.Notification.title) {
                Toggle("", isOn: Binding(
                    get: { settings.supplementEnabled },
                    set: { newValue in update { $0.supplementEnabled = newValue } }
                ))
                .labelsHidden()
                .tint(Palette.pink)
            }

            RowDivider()

            ForEach(Array(SupplementCatalog.presets.enumerated()), id: \.offset) { index, name in
                FormRow(title: name) {
                    Toggle("", isOn: Binding(
                        get: { settings.isSupplementEnabled(name) },
                        set: { newValue in
                            update { $0.setSupplement(name, enabled: newValue) }
                        }
                    ))
                    .labelsHidden()
                    .tint(Palette.pink)
                    .disabled(!settings.supplementEnabled)
                }
                if index < SupplementCatalog.presets.count - 1 {
                    RowDivider()
                }
            }

            RowDivider()

            ForEach(Array(settings.supplementHours.enumerated()), id: \.offset) { index, hour in
                NumericSettingRow(
                    title: timeTitle(index: index),
                    unit: "点",
                    value: hour,
                    range: 0...23
                ) { newValue in
                    update { copy in
                        guard index < copy.supplementHours.count else { return }
                        copy.supplementHours[index] = newValue
                    }
                }
                if index < settings.supplementHours.count - 1 {
                    RowDivider()
                }
            }
        }
        .padding(.horizontal, Layout.pagePadding)
    }

    private var bedtimeCard: some View {
        SettingSection(title: Strings.Notification.bedtimeTitle) {
            FormRow(title: Strings.Notification.title) {
                Toggle("", isOn: Binding(
                    get: { settings.bedtimeEnabled },
                    set: { newValue in update { $0.bedtimeEnabled = newValue } }
                ))
                .labelsHidden()
                .tint(Palette.pink)
            }
            Text(Strings.Notification.bedtime)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .padding(.bottom, 6)
        }
        .padding(.horizontal, Layout.pagePadding)
    }

    private func timeTitle(index: Int) -> String {
        switch index {
        case 0: return Strings.Notification.supplementMorning
        case 1: return Strings.Notification.supplementNoon
        default: return Strings.Notification.supplementEvening
        }
    }

    // MARK: - 持久化

    private func update(_ mutate: @escaping (inout ReminderSettings) -> Void) {
        var copy = settings
        mutate(&copy)
        settings = copy
        Task { await persist(copy) }
    }

    private func persist(_ copy: ReminderSettings) async {
        profile.reminderSettings = copy
        try? context.save()

        let granted = await PermissionManager.requestNotifications()
        authorization = await PermissionManager.notificationAuthorizationStatus()

        if granted {
            await NotificationScheduler.reschedule(profile: profile, checks: checks, now: today)
        } else {
            toastMessage = Strings.Settings.notificationDenied
        }
    }
}
