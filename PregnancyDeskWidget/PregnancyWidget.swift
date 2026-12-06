//
//  PregnancyWidget.swift
//  PregnancyDeskWidget
//
//  小 / 中 / 大三种尺寸（需求文档 8.5）：
//  小：孕周 + 倒计时
//  中：孕周 + 今日打卡进度环 + 下次产检倒计时
//  大：孕周 + 打卡三项进度 + 今日心情 + 下次产检
//  点击任一尺寸跳到首页对应位置。
//

import SwiftUI
import WidgetKit

// MARK: - 时间线

struct SnapshotEntry: TimelineEntry {
    let date: Date
    /// 读不到共享快照时为 nil。此时不展示占位数据，改由视图给出未同步提示。
    let snapshot: WidgetSnapshot?
}

struct SnapshotProvider: TimelineProvider {

    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        completion(SnapshotEntry(date: Date(), snapshot: WidgetSharedStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let now = Date()
        let entry = SnapshotEntry(date: now, snapshot: WidgetSharedStore.load())

        // 至少每 30 分钟刷新一次；跨天后立即刷新，保证打卡进度归零。
        let midnight = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 3),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(1800)
        let nextUpdate = min(midnight, now.addingTimeInterval(1800))

        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

// MARK: - 小组件

struct PregnancyWidget: Widget {

    private let kind = "PregnancyDeskWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            WidgetEntryView(entry: entry)
                .widgetURL(URL(string: "pregnancydesk://home?section=\(section(for: entry.snapshot))"))
                .containerBackground(for: .widget) {
                    PregnancyAccent
                        .headerGradient(weeks: entry.snapshot?.weeks ?? 20, days: entry.snapshot?.days ?? 0)
                }
        }
        .configurationDisplayName(Strings.Widget.displayName)
        .description(Strings.Widget.description)
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }

    /// 小/中/大统一跳到检查卡，便于一眼看到"下次产检"；未同步时跳每日卡。
    private func section(for snapshot: WidgetSnapshot?) -> String {
        (snapshot?.nextCheckName) == nil ? "daily" : "check"
    }
}

// MARK: - 尺寸分发

struct WidgetEntryView: View {

    @Environment(\.widgetFamily) private var family
    let entry: SnapshotEntry

    var body: some View {
        if let snapshot = entry.snapshot {
            switch family {
            case .systemSmall:
                SmallWidgetView(snapshot: snapshot)
            case .systemMedium:
                MediumWidgetView(snapshot: snapshot)
            default:
                LargeWidgetView(snapshot: snapshot)
            }
        } else {
            WidgetUnavailableView()
        }
    }
}

// MARK: - 未同步

/// 首次安装、或签名方式不支持 App Group 时读不到快照。
/// 此处不显示任何孕周数字，避免给出错误信息。
struct WidgetUnavailableView: View {

    private var textColor: Color { Color(hex: 0x3D3A3A) }
    private var secondaryColor: Color { Color(hex: 0x8A8580) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "heart.circle")
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(secondaryColor)

            Text(Strings.Widget.unavailableTitle)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(textColor)

            Text(Strings.Widget.unavailableHint)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(secondaryColor)
                .lineLimit(3)
                .minimumScaleFactor(0.85)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - 小尺寸

struct SmallWidgetView: View {

    let snapshot: WidgetSnapshot

    private var textColor: Color { Color(hex: 0x3D3A3A) }
    private var secondaryColor: Color { Color(hex: 0x8A8580) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(Strings.Gestation.label(weeks: snapshot.weeks, days: snapshot.days))")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(textColor)
                .minimumScaleFactor(0.7)
                .lineLimit(2)

            Text(remainingText)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(secondaryColor)
                .minimumScaleFactor(0.8)
                .lineLimit(2)

            Spacer(minLength: 0)

            HStack(spacing: 4) {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 11, weight: .regular))
                Text("\(Strings.Widget.todayProgress) \(snapshot.todayDone)/\(snapshot.todayTotal)")
                    .font(.system(size: 11, weight: .regular))
            }
            .foregroundStyle(secondaryColor)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var remainingText: String {
        if let overdue = snapshot.overdueDays {
            return Strings.Gestation.overdue(days: overdue)
        }
        return Strings.Gestation.remaining(days: max(snapshot.daysRemaining, 0))
    }
}

// MARK: - 中尺寸

struct MediumWidgetView: View {

    let snapshot: WidgetSnapshot

    private var textColor: Color { Color(hex: 0x3D3A3A) }
    private var secondaryColor: Color { Color(hex: 0x8A8580) }
    private var accent: Color { PregnancyAccent.color(weeks: snapshot.weeks, days: snapshot.days) }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Strings.Gestation.label(weeks: snapshot.weeks, days: snapshot.days))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(textColor)
                    .minimumScaleFactor(0.7)
                    .lineLimit(2)

                Text(remainingText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(secondaryColor)

                Spacer(minLength: 0)

                Text(nextCheckText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(secondaryColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)

            ProgressRing(progress: snapshot.todayProgress, accent: accent)
                .frame(width: 62, height: 62)
                .overlay {
                    VStack(spacing: 0) {
                        Text("\(snapshot.todayDone)/\(snapshot.todayTotal)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(textColor)
                        Text(Strings.Widget.todayProgress)
                            .font(.system(size: 8, weight: .regular))
                            .foregroundStyle(secondaryColor)
                    }
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var remainingText: String {
        if let overdue = snapshot.overdueDays {
            return Strings.Gestation.overdue(days: overdue)
        }
        return Strings.Gestation.remaining(days: max(snapshot.daysRemaining, 0))
    }

    private var nextCheckText: String {
        guard let name = snapshot.nextCheckName, let days = snapshot.nextCheckDays else {
            return Strings.Widget.noCheck
        }
        return "\(Strings.Widget.nextCheck) \(days) \(Strings.Widget.daysUnit) · \(name)"
    }
}

// MARK: - 大尺寸

struct LargeWidgetView: View {

    let snapshot: WidgetSnapshot

    private var textColor: Color { Color(hex: 0x3D3A3A) }
    private var secondaryColor: Color { Color(hex: 0x8A8580) }
    private var accent: Color { PregnancyAccent.color(weeks: snapshot.weeks, days: snapshot.days) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(Strings.Gestation.label(weeks: snapshot.weeks, days: snapshot.days))
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(textColor)

                Spacer(minLength: 6)

                Text(remainingText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(secondaryColor)
            }

            Divider().overlay(Color(hex: 0xEFEAE3))

            row(
                title: Strings.Daily.water,
                detail: "\(snapshot.waterDoneMl) / \(snapshot.waterGoalMl) ml",
                progress: snapshot.waterGoalMl > 0
                    ? min(Double(snapshot.waterDoneMl) / Double(snapshot.waterGoalMl), 1)
                    : 0
            )

            row(
                title: Strings.Daily.move,
                detail: "\(snapshot.moveDone) / \(snapshot.moveTotal)",
                progress: snapshot.moveTotal > 0
                    ? Double(snapshot.moveDone) / Double(snapshot.moveTotal)
                    : 0
            )

            row(
                title: Strings.Daily.care,
                detail: "\(snapshot.careDone) / \(snapshot.careTotal)",
                progress: snapshot.careTotal > 0
                    ? Double(snapshot.careDone) / Double(snapshot.careTotal)
                    : 0
            )

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Text(Strings.Health.mood)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(secondaryColor)

                Text(snapshot.moodEmoji ?? "—")
                    .font(.system(size: 18))

                Spacer(minLength: 6)

                Text(nextCheckText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(secondaryColor)
                    .lineLimit(2)
                    .multilineTextAlignment(.trailing)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var remainingText: String {
        if let overdue = snapshot.overdueDays {
            return Strings.Gestation.overdue(days: overdue)
        }
        return Strings.Gestation.remaining(days: max(snapshot.daysRemaining, 0))
    }

    private var nextCheckText: String {
        guard let name = snapshot.nextCheckName, let days = snapshot.nextCheckDays else {
            return Strings.Widget.noCheck
        }
        return "\(Strings.Widget.nextCheck) \(days) \(Strings.Widget.daysUnit) · \(name)"
    }

    private func row(title: String, detail: String, progress: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(textColor)

                Spacer(minLength: 6)

                Text(detail)
                    .font(.system(size: 12, weight: .regular).monospacedDigit())
                    .foregroundStyle(secondaryColor)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(hex: 0xEFEAE3))
                    Capsule()
                        .fill(accent)
                        .frame(width: proxy.size.width * min(max(progress, 0), 1))
                }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - 进度环

struct ProgressRing: View {

    let progress: Double
    let accent: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: 0xEFEAE3), lineWidth: 6)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    accent,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
    }
}
