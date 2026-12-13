import SwiftUI
import UIKit

struct SettingsView: View {
    @AppStorage("preferredRefreshRate") private var preferredRate: Int = 120
    @AppStorage("selectedPresetID") private var selectedPresetID: String = ""

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                Text("设置")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(icon: "iphone", title: "设备")
                    Card {
                        InfoRow(title: "机型", value: DisplayInfo.marketingName)
                        RowDivider()
                        InfoRow(title: "标识符", value: DisplayInfo.machineIdentifier)
                        RowDivider()
                        InfoRow(title: "系统", value: UIDevice.current.systemVersion)
                        RowDivider()
                        InfoRow(title: "画布", value: DisplayInfo.canvasText)
                        RowDivider()
                        InfoRow(title: "刷新率上限", value: "\(DisplayInfo.maximumFramesPerSecond) Hz")
                        RowDivider()
                        InfoRow(title: "ProMotion", value: DisplayInfo.supportsProMotion ? "支持" : "不支持")
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(icon: "exclamationmark.shield", title: "能力边界")
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            bullet("本 App 可以：读取屏幕上限、以最高 120fps 渲染并实测真实帧率。")
                            bullet("本 App 不能：改写系统分辨率、锁定全局 120Hz、修改 SpringBoard 配置。")
                            bullet("原因：iOS 沙盒禁止写入系统显示配置，相关私有接口只在越狱或内核漏洞环境下可用。")
                        }
                        .padding(16)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(icon: "wrench.and.screwdriver", title: "维护")
                    Card {
                        Button {
                            selectedPresetID = ""
                            preferredRate = 120
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            HStack {
                                Text("恢复默认设置")
                                    .font(.system(size: 16.5))
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 56)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text("高刷实验室 \(version)\n仅供学习与设备自检使用")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.textTertiary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 30)
        }
        .background(Theme.background.ignoresSafeArea())
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Circle()
                .fill(Theme.accent)
                .frame(width: 5, height: 5)
                .padding(.top, 7)
            Text(text)
                .font(.system(size: 13.5))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(4)
        }
    }
}

private struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15.5))
                .foregroundStyle(Theme.textSecondary)
            Spacer(minLength: 10)
            Text(value)
                .font(.system(size: 15.5))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 16)
        .frame(height: 50)
    }
}

