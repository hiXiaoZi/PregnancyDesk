//
//  StatisticsView.swift
//  PregnancyDesk
//
//  数据统计（需求文档 8.2 / 14）：体重、体温、心情三条趋势，横轴为孕周。
//  体温与心情按天记录，绘制在「周 + 天/7」的小数孕周位置上，
//  既保留每天一个点，又满足横轴为孕周的要求。
//  不做任何健康判断，不画正常范围参考线。
//

import Charts
import SwiftData
import SwiftUI

struct StatisticsView: View {

    let profile: UserProfile
    let today: Date

    @Query(sort: [SortDescriptor(\HealthRecord.date)]) private var records: [HealthRecord]

    private struct Point: Identifiable {
        let id: String
        let week: Double
        let value: Double
    }

    // MARK: - 数据

    private var weightPoints: [Point] {
        var latestByWeek: [Int: HealthRecord] = [:]
        for record in records where record.weight != nil {
            let week = Int(floor(PregnancyCalculator.fractionalWeek(on: record.date, lmp: profile.lmpDate)))
            if let existing = latestByWeek[week], existing.date > record.date { continue }
            latestByWeek[week] = record
        }
        return latestByWeek
            .compactMap { week, record in
                guard let weight = record.weight else { return nil }
                return Point(id: "w-\(week)", week: Double(week), value: weight)
            }
            .sorted { $0.week < $1.week }
    }

    private var temperaturePoints: [Point] {
        records.compactMap { record in
            guard let temperature = record.temperature else { return nil }
            return Point(
                id: "t-\(record.dayKey)",
                week: PregnancyCalculator.fractionalWeek(on: record.date, lmp: profile.lmpDate),
                value: temperature
            )
        }
    }

    private var moodPoints: [Point] {
        records.compactMap { record in
            guard let mood = record.mood else { return nil }
            return Point(
                id: "m-\(record.dayKey)",
                week: PregnancyCalculator.fractionalWeek(on: record.date, lmp: profile.lmpDate),
                value: Double(mood.score)
            )
        }
    }

    private var hasAnyData: Bool {
        !weightPoints.isEmpty || !temperaturePoints.isEmpty || !moodPoints.isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Layout.cardSpacing) {
                if hasAnyData {
                    Text(Strings.Statistics.hint)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Layout.pagePadding)

                    weightCard
                    temperatureCard
                    moodCard
                } else {
                    EmptyStateView(text: Strings.Statistics.empty, systemImage: "chart.xyaxis.line")
                        .padding(.top, 60)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) {
            DisclaimerFooter()
                .background(Palette.background.opacity(0.96))
        }
        .navigationTitle(Strings.Statistics.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    // MARK: - 卡片

    private var weightCard: some View {
        chartCard(title: Strings.Statistics.weightChart, points: weightPoints) {
            Chart {
                ForEach(weightPoints) { point in
                    LineMark(
                        x: .value(Strings.Statistics.weekAxis, point.week),
                        y: .value(Strings.Statistics.weightChart, point.value)
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Palette.pink)

                    PointMark(
                        x: .value(Strings.Statistics.weekAxis, point.week),
                        y: .value(Strings.Statistics.weightChart, point.value)
                    )
                    .foregroundStyle(Palette.pink)
                    .symbolSize(36)
                }
            }
            .chartYAxis { numberYAxis }
        }
    }

    private var temperatureCard: some View {
        chartCard(title: Strings.Statistics.temperatureChart, points: temperaturePoints) {
            Chart {
                ForEach(temperaturePoints) { point in
                    LineMark(
                        x: .value(Strings.Statistics.weekAxis, point.week),
                        y: .value(Strings.Statistics.temperatureChart, point.value)
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Palette.lavender)

                    PointMark(
                        x: .value(Strings.Statistics.weekAxis, point.week),
                        y: .value(Strings.Statistics.temperatureChart, point.value)
                    )
                    .foregroundStyle(Palette.lavender)
                    .symbolSize(30)
                }
            }
            .chartYAxis { numberYAxis }
        }
    }

    private var moodCard: some View {
        chartCard(title: Strings.Statistics.moodChart, points: moodPoints) {
            Chart {
                ForEach(moodPoints) { point in
                    LineMark(
                        x: .value(Strings.Statistics.weekAxis, point.week),
                        y: .value(Strings.Statistics.moodChart, point.value)
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Palette.orange)

                    PointMark(
                        x: .value(Strings.Statistics.weekAxis, point.week),
                        y: .value(Strings.Statistics.moodChart, point.value)
                    )
                    .foregroundStyle(Palette.orange)
                    .symbolSize(30)
                }
            }
            .chartYScale(domain: 0.5...5.5)
            .chartYAxis { moodYAxis }
        }
    }

    private func chartCard<Content: View>(
        title: String,
        points: [Point],
        @ViewBuilder chart: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            if points.isEmpty {
                Text(Strings.Statistics.empty)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 80)
            } else {
                chart()
                    .chartXAxis {
                        AxisMarks(values: axisTicks(for: points)) { value in
                            AxisGridLine().foregroundStyle(Palette.divider)
                            AxisValueLabel {
                                if let week = value.as(Double.self) {
                                    Text("\(Int(week)) 周")
                                        .font(Typography.font(.caption))
                                        .foregroundStyle(Palette.secondaryText)
                                }
                            }
                        }
                    }
                    .frame(height: 180)
            }
        }
        .cardSurface()
        .padding(.horizontal, Layout.pagePadding)
    }

    // MARK: - 坐标轴

    /// 横轴刻度：按数据跨度取整周刻度，跨度大时每 4 周一个，跨度小时每 2 周一个。
    private func axisTicks(for points: [Point]) -> [Double] {
        guard let minWeek = points.map(\.week).min(),
              let maxWeek = points.map(\.week).max() else { return [] }
        let lower = floor(minWeek)
        let upper = ceil(maxWeek)
        let span = upper - lower
        if span < 1 { return [lower] }

        let strideWeeks: Double
        switch span {
        case ..<9: strideWeeks = 2
        case ..<25: strideWeeks = 4
        default: strideWeeks = 8
        }

        var ticks: [Double] = [lower]
        var next = lower + strideWeeks
        while next < upper {
            ticks.append(next)
            next += strideWeeks
        }
        if upper > lower { ticks.append(upper) }
        return ticks
    }

    /// 数值纵轴（体重、体温）。
    private var numberYAxis: some AxisContent {
        AxisMarks { value in
            AxisGridLine().foregroundStyle(Palette.divider.opacity(0.6))
            AxisValueLabel {
                if let number = value.as(Double.self) {
                    Text(String(format: "%.1f", number))
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                }
            }
        }
    }

    /// 心情纵轴（用表情代替数字）。刻度值与数据同为 Double，避免 Int/Double 混用错位。
    private var moodYAxis: some AxisContent {
        AxisMarks(values: [1.0, 2.0, 3.0, 4.0, 5.0]) { value in
            AxisGridLine().foregroundStyle(Palette.divider.opacity(0.6))
            AxisValueLabel {
                if let level = value.as(Double.self), let mood = Mood(rawValue: Int(level)) {
                    Text(mood.emoji)
                }
            }
        }
    }
}
