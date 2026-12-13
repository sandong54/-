import SwiftUI

struct PlaceholderView: View {
    let tab: AppTab

    private var description: String {
        switch tab {
        case .beautify:
            return "全局字体、图标与主题替换需要写入 /System/Library 与 SpringBoard 配置，沙盒 App 没有这个权限。"
        case .daemon:
            return "管理守护进程需要 root 与 launchd 访问权限，只有越狱环境或自签 rootless 插件才能做到。"
        case .speed:
            return "改写系统动画时长与调度参数属于私有 API 调用，普通 App 无法生效。"
        case .clean:
            return "这里只能清理本 App 自己的缓存目录。系统级缓存与日志位于其他 App 的沙盒中，无权访问。"
        default:
            return "该模块尚未实现。"
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Theme.card)
                    .frame(width: 96, height: 96)
                Image(systemName: tab.icon)
                    .font(.system(size: 36, weight: .regular))
                    .foregroundStyle(Theme.textTertiary)
            }

            Text(tab.title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .padding(.top, 4)

            Text(description)
                .font(.system(size: 13.5))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 42)

            Text("需要系统级权限")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Theme.accent.opacity(0.15)))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
    }
}
