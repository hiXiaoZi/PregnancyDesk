//
//  NotificationScheduler.swift
//  PregnancyDesk
//
//  本地通知（需求文档 8.6）。全程使用 UNUserNotificationCenter，
//  不使用远程推送；权限在用户首次开启提醒时申请，被拒则全部关闭。
//

import Foundation
import UserNotifications

enum NotificationScheduler {

    private static var center: UNUserNotificationCenter {
        UNUserNotificationCenter.current()
    }

    private static let waterPrefix = "daily.water."
    private static let supplementPrefix = "daily.supplement."
    private static let bedtimeIdentifier = "daily.bedtime"
    private static let checkPrefix = "check."

    /// 依据当前设置重建全部提醒。调用前需确保已获得通知权限。
    static func reschedule(profile: UserProfile, checks: [CheckItem], now: Date = Date()) async {
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional else { return }

        center.removeAllPendingNotificationRequests()

        let settings = profile.reminderSettings

        if settings.waterEnabled {
            await scheduleWater(settings: settings)
        }
        if settings.supplementEnabled {
            await scheduleSupplements(settings: settings)
        }
        if settings.bedtimeEnabled {
            await scheduleDaily(
                identifier: bedtimeIdentifier,
                hour: settings.bedtimeHour,
                title: Strings.Notification.bedtimeTitle,
                body: Strings.Notification.bedtimeBody
            )
        }
        if settings.checkEnabled {
            await scheduleCheckups(settings: settings, checks: checks, now: now)
        }
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    /// 待触发的提醒数量，用于设置页展示状态。
    static func pendingCount() async -> Int {
        await center.pendingNotificationRequests().count
    }

    // MARK: - 具体调度

    private static func scheduleWater(settings: ReminderSettings) async {
        let step = max(settings.waterIntervalHours, 1)
        var hour = settings.waterStartHour

        while hour <= settings.waterEndHour {
            let request = UNNotificationRequest(
                identifier: "\(waterPrefix)\(hour)",
                content: content(
                    title: Strings.Notification.waterTitle,
                    body: Strings.Notification.waterBody
                ),
                trigger: UNCalendarNotificationTrigger(
                    dateMatching: DateComponents(hour: hour, minute: 0),
                    repeats: true
                )
            )
            try? await center.add(request)
            hour += step
        }
    }

    private static func scheduleSupplements(settings: ReminderSettings) async {
        let enabled = SupplementCatalog.presets.filter { settings.isSupplementEnabled($0) }
        guard !enabled.isEmpty else { return }

        let body = String(
            format: Strings.Notification.supplementBodyFormat,
            enabled.joined(separator: "、")
        )

        for (offset, hour) in settings.supplementHours.enumerated() {
            let request = UNNotificationRequest(
                identifier: "\(supplementPrefix)\(offset)",
                content: content(title: Strings.Notification.supplementTitle, body: body),
                trigger: UNCalendarNotificationTrigger(
                    dateMatching: DateComponents(hour: hour, minute: 0),
                    repeats: true
                )
            )
            try? await center.add(request)
        }
    }

    private static func scheduleCheckups(settings: ReminderSettings, checks: [CheckItem], now: Date) async {
        let calendar = DateUtils.calendar

        for item in checks where item.isVisibleInPlan && !item.isDone {
            let fireDay = DateUtils.adding(days: -settings.checkLeadDays, to: item.suggestedDate)
            guard DateUtils.daysBetween(now, fireDay) >= 0 else { continue }

            var components = calendar.dateComponents([.year, .month, .day], from: fireDay)
            components.hour = settings.checkHour
            components.minute = 0
            guard let fireDate = calendar.date(from: components), fireDate > now else { continue }

            let request = UNNotificationRequest(
                identifier: "\(checkPrefix)\(item.uid.uuidString)",
                content: content(
                    title: Strings.Notification.checkTitle,
                    body: String(format: Strings.Notification.checkBodyFormat, item.name)
                ),
                trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            )
            try? await center.add(request)
        }
    }

    private static func scheduleDaily(identifier: String, hour: Int, title: String, body: String) async {
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content(title: title, body: body),
            trigger: UNCalendarNotificationTrigger(
                dateMatching: DateComponents(hour: hour, minute: 0),
                repeats: true
            )
        )
        try? await center.add(request)
    }

    private static func content(title: String, body: String) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        return content
    }
}
