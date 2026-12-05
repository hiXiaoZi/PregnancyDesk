//
//  DailyCardView.swift
//  PregnancyDesk
//
//  首页「每日」卡片（需求文档 7.5）：喝水、运动、护理三组，
//  标题右侧显示当日完成数；喝水带水位动效与 300ms 节流；
//  运动与护理为标签式点选；全部完成时计数变主色并弹一次对勾反馈。
//

import SwiftUI

struct DailyCardView: View {

    let profile: UserProfile
    let tasks: [DailyTask]
    let today: Date

    var onAddWater: () -> Void
    var onSubtractWater: () -> Void
    var onEditWaterTotal: () -> Void
    var onToggle: (DailyTask) -> Void
    var onManage: () -> Void

    private var waterTask: DailyTask? {
        tasks.first(where: \.isWater)
    }

    private var moveTasks: [DailyTask] {
        tasks.filter { $0.type == .move }
    }

    private var careTasks: [DailyTask] {
        tasks.filter { $0.type == .care }
    }

    private var totalCount: Int {
        tasks.count
    }

    private var doneCount: Int {
        tasks.filter(\.isDone).count
    }

    private var isAllDone: Bool {
        totalCount > 0 && doneCount == totalCount
    }

    private var accent: Color {
        PregnancyAccent.color(weeks: profile.gestationalAge(on: today).weeks)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            waterSection
            Divider().overlay(Palette.divider)
            groupSection(title: Strings.Daily.move, tasks: moveTasks)
            groupSection(title: Strings.Daily.care, tasks: careTasks)
        }
        .cardSurface()
        .onChange(of: isAllDone) { _, newValue in
            if newValue {
                Haptics.success()
            }
        }
    }

    // MARK: - 标题

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(Strings.Home.dailyCardTitle)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            Spacer(minLength: 8)

            Text("\(doneCount) / \(totalCount)")
                .font(Typography.number(.body))
                .foregroundStyle(isAllDone ? accent : Palette.secondaryText)

            Button(action: onManage) {
                Text(Strings.Common.manage)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(minHeight: Layout.minimumTap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 喝水

    private var waterSection: some View {
        let goal = profile.waterGoal
        let value = waterTask?.value ?? 0
        let progress = WaterMath.progress(done: value, goal: goal)
        let reached = WaterMath.isReached(done: value, goal: goal)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Strings.Daily.water)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)

                    Button(action: onEditWaterTotal) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(value)")
                                .font(Typography.number(.largeTitle))
                                .foregroundStyle(Palette.primaryText)
                            Text("/ \(goal) \(Strings.Home.waterUnit)")
                                .font(Typography.number(.caption))
                                .foregroundStyle(Palette.secondaryText)
                        }
                        .frame(minHeight: Layout.minimumTap)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(Strings.Daily.inputTotal)，当前 \(value) \(Strings.Home.waterUnit)")
                }

                Spacer(minLength: 8)

                WaterTank(progress: progress, isReached: reached, accent: accent)
                    .frame(width: 28, height: 46)

                Text(Strings.Home.addWater)
                    .font(Typography.number(.body))
                    .foregroundStyle(Palette.primaryText)
                    .padding(.horizontal, 14)
                    .frame(minHeight: Layout.minimumTap)
                    .background(Palette.pink.opacity(0.55), in: Capsule())
                    .contentShape(Capsule())
                    .onTapGesture {
                        onAddWater()
                    }
                    .onLongPressGesture(minimumDuration: 0.45) {
                        onSubtractWater()
                    }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel("再加 200 毫升")
                    .accessibilityHint("长按减少 200 毫升")
            }

            Text(Strings.Daily.waterHint)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
        }
    }

    // MARK: - 运动 / 护理

    private func groupSection(title: String, tasks: [DailyTask]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(tasks, id: \.taskKey) { task in
                    TagChip(
                        title: task.name,
                        isSelected: task.isDone,
                        accent: accent
                    ) {
                        onToggle(task)
                    }
                }

                TagChip(title: Strings.Common.plus, isSelected: false, accent: accent) {
                    onManage()
                }
            }
        }
    }
}

// MARK: - 水位

struct WaterTank: View {

    let progress: Double
    let isReached: Bool
    let accent: Color

    var body: some View {
        GeometryReader { proxy in
            let fillHeight = proxy.size.height * min(max(progress, 0), 1)

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Palette.inset)

                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.55), accent],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: fillHeight)
                    .shadow(color: isReached ? accent.opacity(0.45) : .clear, radius: 6)
            }
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Palette.divider, lineWidth: 1)
            }
        }
        .animation(.easeOut(duration: 0.4), value: progress)
        .accessibilityElement()
        .accessibilityLabel("喝水进度 \(Int(progress * 100)) %")
    }
}
