//
//  RootView.swift
//  PregnancyDesk
//
//  根容器：决定进引导页还是首页；承载面容 ID 锁；
//  负责启动时的一次性播种、日期回拨检测与小组件快照刷新。
//

import SwiftData
import SwiftUI

struct RootView: View {

    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query private var profiles: [UserProfile]

    @StateObject private var lock = AppLockController()
    @State private var didBootstrap = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            if let profile {
                HomeView(profile: profile)
                    .blur(radius: lock.isLocked ? 14 : 0)
                    .allowsHitTesting(!lock.isLocked)
                    .accessibilityHidden(lock.isLocked)

                if lock.isLocked {
                    LockScreenView(controller: lock)
                        .transition(.opacity)
                }
            } else {
                OnboardingView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: lock.isLocked)
        .toast($lock.warningMessage)
        .onAppear(perform: bootstrap)
        .onChange(of: scenePhase) { _, newPhase in
            handleScenePhase(newPhase)
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            refreshForNewDay()
        }
    }

    // MARK: - 启动

    private func bootstrap() {
        guard !didBootstrap else { return }
        didBootstrap = true

        guard let profile else { return }

        AppDataSeeder.seedIfNeeded(context: context, profile: profile)
        detectDateRollback(profile: profile)
        lock.prepare(lockEnabled: profile.lockEnabled)
        WidgetSnapshotWriter.refresh(context: context)
    }

    private func handleScenePhase(_ phase: ScenePhase) {
        guard let profile else { return }

        lock.handleScenePhase(phase, lockEnabled: profile.lockEnabled)

        switch phase {
        case .active:
            AppDataSeeder.seedIfNeeded(context: context, profile: profile)
            detectDateRollback(profile: profile)
            WidgetSnapshotWriter.refresh(context: context)
        case .background:
            try? context.save()
        default:
            break
        }
    }

    /// 系统日期被往回调时只做标记与提示，不删除任何历史记录（需求文档 10.1）。
    private func detectDateRollback(profile: UserProfile) {
        let today = DateUtils.startOfDay(Date())
        let lastKnown = DateUtils.startOfDay(profile.lastKnownDay)

        if today < lastKnown {
            profile.dateRollbackDetected = true
            ToastQueue.enqueue(Strings.Gestation.dateRolledBack)
        }
        if today != lastKnown {
            profile.lastKnownDay = today
        }
        try? context.save()
    }

    private func refreshForNewDay() {
        WidgetSnapshotWriter.refresh(context: context)
    }
}
