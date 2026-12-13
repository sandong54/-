import SwiftUI
import UIKit

// MARK: - 通用卡片容器

struct Card<Content: View>: View {
    var cornerRadius: CGFloat
    let content: Content

    init(cornerRadius: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) { content }
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.055), lineWidth: 0.8)
            )
    }
}

// MARK: - 分组标题

struct SectionHeader: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 18)
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(.leading, 2)
    }
}

// MARK: - 圆角图标块

struct IconTile: View {
    let systemName: String
    let bg: Color
    let fg: Color
    var size: CGFloat = 38

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
            .fill(bg)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: systemName)
                    .font(.system(size: size * 0.45, weight: .semibold))
                    .foregroundStyle(fg)
            )
    }
}

// MARK: - 状态行

struct StatusRow: View {
    let icon: String
    let iconBG: Color
    let iconFG: Color
    let title: String
    let value: String
    var valueColor: Color = Theme.textSecondary
    var showsDot: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            IconTile(systemName: icon, bg: iconBG, fg: iconFG)
            Text(title)
                .font(.system(size: 17))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 8)
            HStack(spacing: 8) {
                Text(value)
                    .font(.system(size: 17))
                    .foregroundStyle(valueColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                if showsDot {
                    Circle()
                        .fill(Theme.textTertiary)
                        .frame(width: 8, height: 8)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 68)
        .contentShape(Rectangle())
    }
}

struct RowDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 0.7)
            .padding(.leading, 68)
    }
}

// MARK: - 分段选择器（60 / 90 / 120）

struct SegmentedRatePicker: View {
    @Binding var selection: Int
    let options: [Int]
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element) { index, value in
                segment(value: value, isLast: index == options.count - 1)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Theme.cardElevated)
        )
        .animation(.spring(response: 0.28, dampingFraction: 0.86), value: selection)
    }

    @ViewBuilder
    private func segment(value: Int, isLast: Bool) -> some View {
        let selected = selection == value
        Button {
            selection = value
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            Text("\(value)")
                .font(.system(size: 17, weight: selected ? .semibold : .regular))
                .foregroundStyle(selected ? Color(hex: 0x0B0B0D) : Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(Color(hex: 0xE9E9EB))
                            .matchedGeometryEffect(id: "segment", in: namespace)
                    }
                }
                .overlay(alignment: .trailing) {
                    if !selected && !isLast {
                        Rectangle()
                            .fill(Theme.hairline)
                            .frame(width: 0.7, height: 18)
                            .offset(x: 0.35)
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

