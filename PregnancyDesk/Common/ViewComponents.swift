//
//  ViewComponents.swift
//  PregnancyDesk
//
//  跨页面复用的展示组件：卡片标题行、状态标签、标签芯片、空状态、
//  免责小字、轻提示、流式布局、数字输入过滤。
//  这些组件只消费 DesignToken 与 Strings，不自带业务逻辑。
//

import SwiftUI

// MARK: - 卡片标题行

/// 卡片标题 + 右侧「全部 >」。整个行可点击时由调用方包 Button。
struct SectionHeader: View {
    let title: String
    var trailingText: String? = nil
    var trailingAction: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            Spacer(minLength: 8)

            if let trailingText, let trailingAction {
                Button(action: trailingAction) {
                    HStack(spacing: 2) {
                        Text(trailingText)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(minHeight: Layout.minimumTap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - 状态标签

struct StatusBadge: View {
    let status: CheckStatus

    var body: some View {
        Text(status.title)
            .font(Typography.font(.caption))
            .foregroundStyle(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background, in: Capsule())
            .overlay {
                if status == .pending {
                    Capsule().strokeBorder(Palette.pink, lineWidth: 1)
                }
            }
    }

    private var foreground: Color {
        switch status {
        case .pending: return Palette.primaryText
        case .done: return Palette.secondaryText
        case .missed: return Palette.secondaryText
        }
    }

    private var background: Color {
        switch status {
        case .pending: return Color.clear
        case .done: return Palette.doneFill
        case .missed: return Color.clear
        }
    }
}

// MARK: - 标签芯片

struct TagChip: View {
    let title: String
    var isSelected: Bool
    var accent: Color = Palette.pink
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typography.font(.body))
                .foregroundStyle(isSelected ? Palette.primaryText : Palette.secondaryText)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ? accent.opacity(0.55) : Palette.inset,
                    in: Capsule()
                )
                .overlay {
                    Capsule().strokeBorder(isSelected ? accent : Color.clear, lineWidth: 1)
                }
                .frame(minHeight: 38)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - 空状态

struct EmptyStateView: View {
    let text: String
    var systemImage: String = "sparkles"
    var showsDashedAdd: Bool = false

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                if showsDashedAdd {
                    Circle()
                        .strokeBorder(
                            Palette.divider,
                            style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])
                        )
                        .frame(width: 52, height: 52)
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Palette.secondaryText)
                } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(Palette.secondaryText)
                        .frame(width: 52, height: 52)
                }
            }
            Text(text)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

// MARK: - 免责小字

struct DisclaimerFooter: View {
    var text: String = Strings.Disclaimer.body

    var body: some View {
        Text(text)
            .font(Typography.font(.caption))
            .foregroundStyle(Palette.secondaryText)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
            .padding(.bottom, 8)
            .padding(.horizontal, Layout.pagePadding)
    }
}

// MARK: - 轻提示

struct ToastModifier: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message {
                    Text(message)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.primaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)
                        .padding(.horizontal, Layout.pagePadding)
                        .padding(.bottom, 28)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .accessibilityAddTraits(.isStaticText)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: message)
            .task(id: message) {
                guard message != nil else { return }
                try? await Task.sleep(nanoseconds: 2_400_000_000)
                message = nil
            }
    }
}

extension View {
    /// 底部轻提示，2.4 秒后自动消失。
    func toast(_ message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }
}

// MARK: - 流式布局

/// 标签换行布局，用于症状、补剂、打卡项目等不定数量的芯片。
// 注意：本工程的设计令牌里有一个名为 Layout 的命名空间（间距常量），
// 会遮蔽 SwiftUI.Layout 协议，因此这里必须用 SwiftUI.Layout 与 LayoutSubviews 全名限定。
struct FlowLayout: SwiftUI.Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout Void) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var widest: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth > 0 && rowWidth + spacing + size.width > maxWidth {
                totalHeight += rowHeight + lineSpacing
                widest = max(widest, rowWidth)
                rowWidth = size.width
                rowHeight = size.height
            } else {
                rowWidth += (rowWidth > 0 ? spacing : 0) + size.width
                rowHeight = max(rowHeight, size.height)
            }
        }

        totalHeight += rowHeight
        widest = max(widest, rowWidth)
        let width = maxWidth.isFinite ? maxWidth : widest
        return CGSize(width: width, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout Void) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - 数字输入过滤

enum NumberInput {

    /// 仅保留数字与一个小数点，并按需限制小数位。
    /// 非法字符（字母、负号）直接丢弃，不弹错误（需求文档 10.5）。
    static func sanitize(_ raw: String, allowsDecimal: Bool, maxFractionDigits: Int = 1) -> String {
        var result = ""
        var hasDot = false
        var fractionCount = 0

        for character in raw {
            if character.isNumber {
                if hasDot {
                    guard fractionCount < maxFractionDigits else { continue }
                    fractionCount += 1
                }
                result.append(character)
            } else if allowsDecimal, (character == "." || character == "．"), !hasDot, !result.isEmpty {
                hasDot = true
                result.append(".")
            }
        }
        return result
    }

    static func integer(from raw: String, upperBound: Int) -> Int? {
        let digits = raw.filter { $0.isNumber }
        guard let value = Int(digits) else { return nil }
        return min(value, upperBound)
    }
}

// MARK: - 表单行

/// 设置与详情页统一的"标题 + 右侧内容"行。
struct FormRow<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(title)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
            Spacer(minLength: 8)
            trailing()
        }
        .frame(minHeight: Layout.minimumTap)
    }
}

/// 分组小标题，用于表单分区。
struct FormSectionLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typography.font(.caption))
            .foregroundStyle(Palette.secondaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 顶部提示条，用于 45 周核对、日期回拨、权限被拒等场景。
struct NoticeBanner: View {
    let text: String
    var tint: Color = Palette.warning

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 14, weight: .medium))
            Text(text)
                .font(Typography.font(.caption))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.primaryText)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.35), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
