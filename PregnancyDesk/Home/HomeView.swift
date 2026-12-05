//
//  HomeView.swift
//  PregnancyDesk
//
//  首页：问候区 + 检查 / 每日 / 健康 / 报告单 / 购物五张卡片，
//  顺序固定、不可调换（需求文档 7、验收 1）。无 Tab 栏。
//  同时承担全 App 的导航与深链接落点。
//

import SwiftData
import SwiftUI

enum HomeSection: String {
    case check
    case daily
    case health
    case report
    case shopping
}

enum HomeRoute: Hashable {
    case checkList
    case checkDetail(UUID)
    case reportArchive
    case reportDetail(UUID)
    case shoppingCategory(String)
    case settings
}

private enum HomeSheet: String, Identifiable {
    case avatar
    case dailyManage
    case waterTotal
    case health
    case reportImport

    var id: String { rawValue }
}

struct HomeView: View {

    let profile: UserProfile

    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    @Query(sort: [SortDescriptor(\CheckItem.sortIndex)]) private var checks: [CheckItem]
    @Query(sort: [SortDescriptor(\DailyTemplate.sortIndex)]) private var templates: [DailyTemplate]
    @Query private var tasks: [DailyTask]
    @Query private var healthRecords: [HealthRecord]
    @Query(sort: [SortDescriptor(\Report.date, order: .reverse)]) private var reports: [Report]
    @Query private var shoppingItems: [ShoppingItem]

    @State private var today = Date()
    @State private var path = NavigationPath()
    @State private var activeSheet: HomeSheet?
    @State private var scrollTarget: HomeSection?
    @State private var toastMessage: String?

    // MARK: - 派生数据

    private var age: GestationalAge {
        profile.gestationalAge(on: today)
    }

    private var remainingDays: Int {
        profile.daysRemaining(on: today)
    }

    private var todayKey: String {
        DateUtils.dayKey(for: today)
    }

    private var todayTasks: [DailyTask] {
        DailyService.visibleTasks(tasks.filter { $0.dayKey == todayKey }, templates: templates)
    }

    private var todayHealth: HealthRecord? {
        healthRecords.first { $0.dayKey == todayKey }
    }

    private var latestReports: [Report] {
        Array(reports.prefix(3))
    }

    private var cardChecks: [CheckItem] {
        CheckPlanner.cardItems(checks, weeks: age.weeks, today: today)
    }

    private var showsThisWeek: Bool {
        !CheckPlanner.itemsThisWeek(checks, weeks: age.weeks).isEmpty
    }

    private var nextCheck: CheckItem? {
        CheckPlanner.nextUpcoming(checks, today: today)
    }

    private var waterTask: DailyTask? {
        todayTasks.first(where: \.isWater)
    }

    // MARK: - 视图

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: Layout.cardSpacing) {
                        HomeHeaderView(
                            profile: profile,
                            today: today,
                            age: age,
                            remainingDays: remainingDays,
                            onAvatarTap: { activeSheet = .avatar },
                            onSettingsTap: { path.append(HomeRoute.settings) }
                        )

                        VStack(spacing: Layout.cardSpacing) {
                            checkCard
                            dailyCard
                            healthCard
                            reportCard
                            shoppingCard
                        }
                        .padding(.horizontal, Layout.pagePadding)
                    }
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .background(Palette.background)
                .onChange(of: scrollTarget) { _, target in
                    guard let target else { return }
                    withAnimation(.easeInOut(duration: 0.25)) {
                        proxy.scrollTo(target.rawValue, anchor: .center)
                    }
                    scrollTarget = nil
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                destination(for: route)
            }
        }
        .toast($toastMessage)
        .sheet(item: $activeSheet, onDismiss: {
            if let message = ToastQueue.dequeue() {
                toastMessage = message
            }
        }) { sheet in
            sheetContent(for: sheet)
        }
        .onOpenURL(perform: handleDeepLink)
        .onAppear(perform: prepareToday)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                prepareToday()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            today = Date()
            prepareToday()
        }
    }

    private var checkCard: some View {
        CheckCardView(
            items: cardChecks,
            nextCheck: nextCheck,
            today: today,
            showsThisWeekLabel: showsThisWeek,
            onOpenList: { path.append(HomeRoute.checkList) },
            onSelect: { item in path.append(HomeRoute.checkDetail(item.uid)) }
        )
        .id(HomeSection.check.rawValue)
    }

    private var dailyCard: some View {
        DailyCardView(
            profile: profile,
            tasks: todayTasks,
            today: today,
            onAddWater: { adjustWater(by: WaterMath.step) },
            onSubtractWater: { adjustWater(by: -WaterMath.step) },
            onEditWaterTotal: { activeSheet = .waterTotal },
            onToggle: { task in
                DailyService.toggle(task, context: context)
                refreshSnapshot()
            },
            onManage: { activeSheet = .dailyManage }
        )
        .id(HomeSection.daily.rawValue)
    }

    private var healthCard: some View {
        HealthCardView(record: todayHealth) {
            activeSheet = .health
        }
        .id(HomeSection.health.rawValue)
    }

    private var reportCard: some View {
        ReportCardView(
            reports: latestReports,
            onOpenArchive: { path.append(HomeRoute.reportArchive) },
            onSelect: { report in path.append(HomeRoute.reportDetail(report.uid)) },
            onAdd: { activeSheet = .reportImport }
        )
        .id(HomeSection.report.rawValue)
    }

    private var shoppingCard: some View {
        ShoppingCardView(
            items: shoppingItems,
            monthlyBudget: profile.monthlyBudget,
            today: today,
            onOpenCategory: { category in path.append(HomeRoute.shoppingCategory(category.rawValue)) }
        )
        .id(HomeSection.shopping.rawValue)
    }

    // MARK: - 目的地

    @ViewBuilder
    private func destination(for route: HomeRoute) -> some View {
        switch route {
        case .checkList:
            CheckListView(profile: profile, today: today)
        case .checkDetail(let uid):
            CheckDetailView(itemUID: uid, profile: profile, today: today)
        case .reportArchive:
            ReportArchiveView(profile: profile, today: today)
        case .reportDetail(let uid):
            ReportFullscreenView(startUID: uid, profile: profile)
        case .shoppingCategory(let raw):
            ShoppingCategoryDetailView(
                category: ShoppingCategory(rawValue: raw) ?? .maternity,
                profile: profile,
                today: today
            )
        case .settings:
            SettingsView(profile: profile, today: today)
        }
    }

    // MARK: - 弹窗

    @ViewBuilder
    private func sheetContent(for sheet: HomeSheet) -> some View {
        switch sheet {
        case .avatar:
            AvatarPickerSheet(profile: profile) { refreshSnapshot() }
        case .dailyManage:
            DailyManageView(profile: profile, date: today)
        case .waterTotal:
            WaterTotalSheet(
                goal: profile.waterGoal,
                currentValue: waterTask?.value ?? 0
            ) { total in
                guard let waterTask else { return }
                DailyService.setWaterTotal(total, task: waterTask, goal: profile.waterGoal, context: context)
                refreshSnapshot()
            }
        case .health:
            HealthRecordSheet(profile: profile, date: today, existing: todayHealth) {
                refreshSnapshot()
            }
        case .reportImport:
            ReportImportSheet(profile: profile) {
                refreshSnapshot()
            }
        }
    }

    // MARK: - 行为

    private func adjustWater(by delta: Int) {
        guard let waterTask else { return }
        DailyService.adjustWater(by: delta, task: waterTask, goal: profile.waterGoal, context: context)
        refreshSnapshot()
    }

    private func prepareToday() {
        today = Date()
        DailyService.ensureTasks(for: today, templates: templates, context: context)
        refreshSnapshot()
        if let message = ToastQueue.dequeue() {
            toastMessage = message
        }
    }

    private func refreshSnapshot() {
        WidgetSnapshotWriter.refresh(context: context, today: today)
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "pregnancydesk" else { return }
        let sectionValue = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first(where: { $0.name == "section" })?
            .value

        if let sectionValue, let section = HomeSection(rawValue: sectionValue) {
            scrollTarget = section
        }
    }
}
