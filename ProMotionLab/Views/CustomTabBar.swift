import SwiftUI
import UIKit

// MARK: - 底部标签

enum AppTab: String, CaseIterable, Identifiable {
    case beautify, display, daemon, toolbox, settings, speed, clean

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beautify: return "美化"
        case .display:  return "显示"
        case .daemon:   return "守护进程"
        case .toolbox:  return "工具箱"
        case .settings: return "设置"
        case .speed:    return "极速"
        case .clean:    return "清理"
        }
    }

    var icon: String {
        switch self {
        case .beautify: return "sparkles"
        case .display:  return "display"
        case .daemon:   return "gearshape.2"
        case .toolbox:  return "wrench.and.screwdriver"
        case .settings: return "gearshape"
        case .speed:    return "bolt.fill"
        case .clean:    return "trash"
        }
    }
}

struct CustomTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                let active = tab == selection
                Button {
                    selection = tab
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 21, weight: active ? .semibold : .regular))
                            .frame(height: 24)
                        Text(tab.title)
                            .font(.system(size: 9.5, weight: active ? .semibold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(active ? Theme.accent : Theme.textTertiary)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
            }
        }
        .padding(.top, 9)
        .padding(.bottom, 1)
        .background(
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Theme.background.opacity(0.55)
            }
            .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: 0.7)
        }
    }
}

