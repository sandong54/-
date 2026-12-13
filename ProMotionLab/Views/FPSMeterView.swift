import SwiftUI
import UIKit

/// 实时帧率表：用 TimelineView(.animation) 驱动 Canvas，
/// 画的是一条真正由逐帧回调推进的波形——掉帧会直接看得见。
struct FPSMeterView: View {
    @AppStorage("preferredRefreshRate") private var preferredRate: Int = 120
    @StateObject private var monitor = FPSMonitor()

    private var maxRate: Int { DisplayInfo.maximumFramesPerSecond }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 26) {
                Text("帧率实测")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)

                waveCard

                HStack(spacing: 12) {
                    StatTile(title: "屏幕上限", value: "\(maxRate)", unit: "Hz",
                             color: maxRate > 60 ? Theme.lightning : Theme.textSecondary)
                    StatTile(title: "实测档位", value: "\(monitor.measuredRate)", unit: "Hz",
                             color: monitor.measuredRate >= 90 ? Color(hex: 0x30D158) : Theme.accent)
                    StatTile(title: "最差帧", value: String(format: "%.1f", monitor.worstFrameMS), unit: "ms",
                             color: monitor.worstFrameMS > 20 ? Color(hex: 0xFF9F0A) : Theme.textPrimary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(icon: "speedometer", title: "目标档位")
                    Card {
                        HStack(spacing: 14) {
                            IconTile(systemName: "bolt.fill", bg: Theme.tileBlueBG, fg: Theme.tileBlueFG)
                            Text("请求帧率")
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

                Button {
                    if monitor.isRunning {
                        monitor.stop()
                    } else {
                        monitor.start(target: preferredRate)
                    }
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Text(monitor.isRunning ? "停止测量" : "开始测量")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(monitor.isRunning ? Color(hex: 0x2C2C31) : Theme.accentDeep)
                        )
                }
                .buttonStyle(.plain)

                Text("波形由 CADisplayLink 逐帧驱动。如果实际只有 60fps，波形会明显变“卡”；拉到 120fps 时肉眼可辨的顺滑度会翻倍。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .lineSpacing(4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 30)
        }
        .background(Theme.background.ignoresSafeArea())
        .onDisappear { monitor.stop() }
    }

    private var waveCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.card)

            TimelineView(.animation(minimumInterval: 1.0 / 240.0)) { timeline in
                Canvas { context, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let mid = size.height / 2
                    let amp = size.height * 0.26

                    var path = Path()
                    var x: CGFloat = 0
                    while x <= size.width {
                        let phase = Double(x / size.width) * .pi * 4 + t * 5
                        let envelope = 0.55 + 0.45 * sin(t * 1.3)
                        let y = mid + CGFloat(sin(phase) * Double(amp) * envelope)
                        if x == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                        x += 1
                    }

                    let shading = GraphicsContext.Shading.linearGradient(
                        Gradient(colors: [Theme.accent.opacity(0.15), Theme.accent, Color(hex: 0x5AC8FA)]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: 0)
                    )

                    context.stroke(path, with: shading, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    context.addFilter(.blur(radius: 8))
                    context.stroke(path, with: shading, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                }
                .padding(.vertical, 18)
            }

            VStack(spacing: 2) {
                Text("\(Int(monitor.fps))")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .monospacedDigit()
                Text("FPS")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .frame(height: 220)
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(color)
                    .monospacedDigit()
                Text(unit)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.card)
        )
    }
}

