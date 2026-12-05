//
//  HomeHeaderView.swift
//  PregnancyDesk
//
//  顶部问候区（需求文档 7.1）：
//  渐变背景随孕周过渡；头像可换；日期星期、孕周、剩余天数三行文案；
//  问候语按当天固定，跨天自动刷新；超过 40 周追加「随时准备迎接宝宝」，
//  超过 45 周追加核对日期的提示但不锁功能。
//

import SwiftUI

struct HomeHeaderView: View {

    let profile: UserProfile
    let today: Date
    let age: GestationalAge
    let remainingDays: Int

    var onAvatarTap: () -> Void
    var onSettingsTap: () -> Void

    private var accent: Color {
        PregnancyAccent.color(weeks: age.weeks, days: age.days)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                Button(action: onAvatarTap) {
                    AvatarView(kind: profile.avatarKind, photoName: profile.avatarPhotoName, size: Layout.avatarSize)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Strings.Home.avatarAccessibility)

                Spacer(minLength: 8)

                Button(action: onSettingsTap) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(Palette.primaryText.opacity(0.75))
                        .frame(width: Layout.minimumTap, height: Layout.minimumTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Strings.Home.settingsAccessibility)
            }

            Text(GreetingLibrary.title(for: today))
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.primaryText.opacity(0.6))

            Text(GreetingLibrary.greeting(for: today))
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            Text(DateUtils.Text.headerDate(today))
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.primaryText.opacity(0.65))

            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(age.label)
                    .font(Typography.number(.largeTitle))
                    .foregroundStyle(Palette.primaryText)

                Text(PregnancyCalculator.remainingText(daysRemaining: remainingDays))
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText.opacity(0.75))
                    .lineLimit(2)
            }

            if age.weeks > 40 {
                Text(Strings.Gestation.readyForBaby)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText.opacity(0.75))
            }
        }
        .padding(.horizontal, Layout.pagePadding)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, minHeight: Layout.headerHeight, alignment: .topLeading)
        .background(
            PregnancyAccent
                .headerGradient(weeks: age.weeks, days: age.days)
                .ignoresSafeArea(edges: .top)
        )
        .overlay(alignment: .bottom) {
            if age.weeks > PregnancyCalculator.maxReasonableWeeks {
                NoticeBanner(text: Strings.Gestation.over45Weeks)
                    .padding(.horizontal, Layout.pagePadding)
                    .padding(.bottom, 6)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(
            "\(GreetingLibrary.title(for: today))，\(age.label)，\(PregnancyCalculator.remainingText(daysRemaining: remainingDays))"
        )
    }
}

// MARK: - 头像

struct AvatarView: View {
    let kind: AvatarKind
    let photoName: String?
    var size: CGFloat = Layout.avatarSize

    var body: some View {
        ZStack {
            if case .photo = kind, let photoName, let image = AvatarStore.load(named: photoName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                AvatarIllustration(index: illustrationIndex)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay {
            Circle().strokeBorder(Color.white.opacity(0.7), lineWidth: 1.5)
        }
    }

    private var illustrationIndex: Int {
        if case .illustration(let index) = kind { return index }
        return 0
    }
}

/// 6 款纯代码绘制的扁平线条头像，替代文档中未提供的插画素材。
struct AvatarIllustration: View {
    let index: Int

    private static let symbols = ["leaf", "moon.stars", "sun.max", "heart", "sparkles", "cloud.sun"]
    private static let backgrounds: [UInt32] = [0xF7C7CE, 0xD9CDEF, 0xF8D3B8, 0xF7C7CE, 0xD9CDEF, 0xF8D3B8]

    var body: some View {
        let safeIndex = min(max(index, 0), AvatarKind.illustrationCount - 1)
        ZStack {
            Circle().fill(Color(hex: Self.backgrounds[safeIndex]).opacity(0.65))
            Image(systemName: Self.symbols[safeIndex])
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(Palette.primaryText.opacity(0.7))
        }
    }
}
