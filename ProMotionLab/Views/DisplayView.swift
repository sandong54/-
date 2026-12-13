import SwiftUI
import UIKit

struct DisplayView: View {

    @AppStorage("preferredRefreshRate") private var preferredRate: Int = 120
    @AppStorage("selectedPresetID") private var selectedPresetID: String = ""

    @StateObject private var monitor = FPSMonitor()
    @State private var result: ApplyResult?
    @State private var isApplying = false
    @State private var showBackupSheet = false
    @State private var backupEnabled = false

    private let presets = DevicePreset.all

    private var selectedPreset: DevicePreset {
        presets.first { $0.id == selectedPresetID }
            ?? DevicePreset.matchedWithCurrent
            ?? presets[presets.count - 1]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                titleBar
                statusSection
                presetSection
                refreshRateSection
                applyButton
                footerNote
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 30)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear {
            if selectedPresetID.isEmpty {
                selectedPresetID = selectedPreset.id
            }
        }
        .sheet(item: $result) { item in
            ApplyResultSheet(result: item)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showBackupSheet) {
            BackupSheet(backupEnabled: $backupEnabled)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - 标题

    private var titleBar: some View {
        Text("分辨率")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(Theme.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
            .padding(.bottom, 22)
    }

    // MARK: - 状态

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(icon: "info.circle.fill", title: "状态")

            Card {
                StatusRow(
                    icon: "display",
                    iconBG: Theme.tilePurpleBG,
                    iconFG: Theme.tilePurpleFG,
                    title: "当前画布",
                    value: DisplayInfo.canvasText,
                    valueColor: Theme.textPrimary
                )
                RowDivider()
                StatusRow(
                    icon: "speedometer",
                    iconBG: Theme.tileTealBG,
                    iconFG: Theme.tileTealFG,
                    title: "刷新率上限",
                    value: "\(DisplayInfo.maximumFramesPerSecond) Hz",
                    valueColor: Theme.textPrimary
                )
                RowDivider()
                Button {
                    showBackupSheet = true
                } label: {
                    StatusRow(
                        icon: "internaldrive.fill",
                        iconBG: Theme.tileGreenBG,
                        iconFG: Theme.tileGreenFG,
                        title: "原始配置备份",
                        value: backupEnabled ? "已记录" : "尚未备份",
                        showsDot: !backupEnabled
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 34)
    }

    // MARK: - 整机预设

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(icon: "cpu", title: "整机预设")

            Card {
                ForEach(Array(presets.enumerated()), id: \.element.id) { index, preset in
                    Button {
                        withAnimation(.easeOut(duration: 0.16)) {
                            selectedPresetID = preset.id
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        PresetRow(preset: preset, isSelected: preset.id == selectedPreset.id)
                    }
                    .buttonStyle(.plain)

                    if index < presets.count - 1 {
                        Rectangle()
                            .fill(Theme.hairline)
                            .frame(height: 0.7)
                            .padding(.leading, 16)
                    }
                }
            }

            Text("预设用于对齐目标画布并校准测速。系统画布与全局刷新率的写入需要私有 API，沙盒内不会生效，也不会损坏设备。")
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.textTertiary)
                .lineSpacing(4)
                .padding(.top, 2)
                .padding(.horizontal, 2)
        }
        .padding(.bottom, 30)
    }

    // MARK: - 刷新率

    private var refreshRateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(icon: "waveform.path", title: "刷新率")

            Card {
                HStack(spacing: 14) {
                    IconTile(
                        systemName: "speedometer",
                        bg: Theme.tileBlueBG,
                        fg: Theme.tileBlueFG
                    )
                    Text("刷新率")
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: 8)
                    SegmentedRatePicker(selection: $preferredRate, options: [60, 90, 120])
                        .frame(width: 190)
                }
                .padding(.horizontal, 16)
                .frame(height: 68)
            }
        }
    }

    // MARK: - 应用按钮

    private var applyButton: some View {
        Button(action: apply) {
            HStack(spacing: 10) {
                if isApplying {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .scaleEffect(0.9)
                }
                Text(isApplying ? "测量中…" : "应用刷新率")
                    .font(.system(size: 19, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.applyGradient)
            )
            .shadow(color: Theme.accent.opacity(0.35), radius: 16, x: 0, y: 8)
            .opacity(isApplying ? 0.85 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isApplying)
        .padding(.top, 26)
    }

    private var footerNote: some View {
        Text("测量时长 2 秒，取平均帧率。结果只反映本 App 的渲染管线，不代表系统全局状态。")
            .font(.system(size: 11.5))
            .foregroundStyle(Theme.textTertiary)
            .lineSpacing(3)
            .padding(.top, 14)
            .padding(.horizontal, 4)
    }

    // MARK: - 动作

    private func apply() {
        guard !isApplying else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        isApplying = true

        monitor.start(target: preferredRate)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            let measured = monitor.averageFPS > 0 ? monitor.averageFPS : monitor.fps
            let worst = monitor.worstFrameMS
            monitor.stop()
            isApplying = false
            result = ApplyResult(
                requested: preferredRate,
                maximum: DisplayInfo.maximumFramesPerSecond,
                measured: measured,
                worstFrameMS: worst,
                preset: selectedPreset
            )
        }
    }
}

// MARK: - 预设行

struct PresetRow: View {
    let preset: DevicePreset
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 7) {
                    Text(preset.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)

                    if preset.matchesCurrentDevice {
                        Text("本机")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Theme.accent.opacity(0.16)))
                    }
                }

                Text(preset.resolutionText)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer(minLength: 6)

            if preset.isProMotion {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.lightning)
            }

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 82)
        .contentShape(Rectangle())
    }
}

// MARK: - 备份说明

struct BackupSheet: View {
    @Binding var backupEnabled: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("原始配置备份")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            Text("真正的分辨率 / 刷新率改写工具，会先把系统的显示配置写进 /var/mobile 并生成回滚脚本，再调用私有接口。")
                .font(.system(size: 15))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(5)

            Text("沙盒 App 既写不了系统目录，也拿不到 SpringBoard 的配置。这里的「记录」只保存本设备当前画布尺寸，用于对齐参考。")
                .font(.system(size: 15))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(5)

            Spacer(minLength: 0)

            Button {
                backupEnabled = true
                dismiss()
            } label: {
                Text("记录当前画布")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Theme.applyGradient)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(24)
    }
}


