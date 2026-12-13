import SwiftUI

struct ApplyResult: Identifiable {
    let id = UUID()
    let requested: Int
    let maximum: Int
    let measured: Double
    let worstFrameMS: Double
    let preset: DevicePreset
}

struct ApplyResultSheet: View {
    let result: ApplyResult
    @Environment(\.dismiss) private var dismiss
    @State private var progress: Double = 0

    private var achieved: Bool { result.measured >= Double(result.requested) - 6 }
    private var hardwareLimited: Bool { result.maximum <= 60 }

    private var title: String {
        if hardwareLimited { return "屏幕硬件只有 \(result.maximum)Hz" }
        return achieved ? "已跑满 \(result.requested)Hz" : "未达到 \(result.requested)Hz"
    }

    private var accent: Color {
        if hardwareLimited { return Color(hex: 0xFF9F0A) }
        return achieved ? Color(hex: 0x30D158) : Color(hex: 0xFF9F0A)
    }

    private var detail: String {
        if hardwareLimited {
            return "这台设备的屏幕物理上限是 \(result.maximum)Hz。刷新率由面板与显示驱动决定，任何 App 都无法把它改成 120Hz。"
        }
        if achieved {
            return "渲染管线稳定在 \(Int(result.measured))fps。注意：ProMotion 面板在画面静止时会自动降到 10–24Hz 省电，画面一动就回到高刷，这不是掉帧。"
        }
        return "系统只放行了约 \(Int(result.measured))fps。请确认 Info.plist 里的 CADisableMinimumFrameDurationOnPhone 为 true，并关闭低电量模式、退出录屏后再测一次。"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Text("刷新率测量结果")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.top, 26)
                    .padding(.bottom, 22)

                gauge

                Text(title)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(accent)
                    .padding(.top, 22)

                Text(detail)
                    .font(.system(size: 13.5))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 24)
                    .padding(.top, 10)

                Card {
                    ResultRow(title: "目标机型", value: result.preset.name)
                    RowDivider()
                    ResultRow(title: "目标画布", value: "\(Theme.number(result.preset.width)) × \(Theme.number(result.preset.height))")
                    RowDivider()
                    ResultRow(title: "请求档位", value: "\(result.requested) Hz")
                    RowDivider()
                    ResultRow(title: "屏幕上限", value: "\(result.maximum) Hz")
                    RowDivider()
                    ResultRow(title: "实测平均", value: "\(Int(result.measured)) fps", highlight: true)
                    RowDivider()
                    ResultRow(title: "最差帧间隔", value: String(format: "%.1f ms", result.worstFrameMS))
                }
                .padding(.top, 26)

                Text("全局强制 120Hz 需要改写系统显示配置（私有 API / SpringBoard），只有越狱或内核漏洞环境才做得到。本次测量没有对系统做任何写入。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .lineSpacing(4)
                    .padding(.top, 16)

                Button {
                    dismiss()
                } label: {
                    Text("完成")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 17, style: .continuous)
                                .fill(Theme.applyGradient)
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 22)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 34)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                progress = min(result.measured / Double(max(result.requested, 1)), 1)
            }
        }
    }

    private var gauge: some View {
        ZStack {
            Circle()
                .stroke(Theme.cardElevated, lineWidth: 14)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [accent.opacity(0.55), accent],
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: accent.opacity(0.5), radius: 10)

            VStack(spacing: 2) {
                Text("\(Int(result.measured))")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .contentTransition(.numericText())
                Text("fps")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(width: 184, height: 184)
    }
}

private struct ResultRow: View {
    let title: String
    let value: String
    var highlight: Bool = false

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15.5))
                .foregroundStyle(Theme.textSecondary)
            Spacer(minLength: 10)
            Text(value)
                .font(.system(size: 15.5, weight: highlight ? .semibold : .regular))
                .foregroundStyle(highlight ? Theme.accent : Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
    }
}
