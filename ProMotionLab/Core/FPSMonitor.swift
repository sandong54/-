import Foundation
import QuartzCore
import Combine

/// 用 CADisplayLink 实测真实回调帧率。
/// 这是“验证”刷新率是否真的跑满的唯一公开手段——iOS 不允许 App 直接读取或设置屏幕刷新率。
final class FPSMonitor: NSObject, ObservableObject {

    @Published private(set) var fps: Double = 0
    @Published private(set) var worstFrameMS: Double = 0
    @Published private(set) var isRunning = false
    /// 实测得到的帧间隔对应的“刷新率”档位
    @Published private(set) var measuredRate: Int = 0
    /// 本次测量开始至今的平均帧率
    @Published private(set) var averageFPS: Double = 0

    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0
    private var windowStart: CFTimeInterval = 0
    private var frameCount = 0
    private var worstInWindow: CFTimeInterval = 0
    private var targetFPS: Int = 120
    private var sessionStart: CFTimeInterval = 0
    private var totalFrames = 0

    func start(target: Int) {
        stop()
        targetFPS = target
        frameCount = 0
        totalFrames = 0
        worstInWindow = 0
        lastTimestamp = 0
        fps = 0
        averageFPS = 0
        worstFrameMS = 0
        measuredRate = 0

        let newLink = CADisplayLink(target: self, selector: #selector(step(_:)))
        if #available(iOS 15.0, *) {
            newLink.preferredFrameRateRange = CAFrameRateRange(
                minimum: Float(max(30, target)),
                maximum: Float(max(target, target)),
                preferred: Float(target)
            )
        } else {
            newLink.preferredFramesPerSecond = target
        }
        newLink.add(to: .main, forMode: .common)
        link = newLink
        isRunning = true
    }

    func stop() {
        link?.invalidate()
        link = nil
        isRunning = false
    }

    @objc private func step(_ displayLink: CADisplayLink) {
        let now = displayLink.timestamp
        defer { lastTimestamp = now }

        if lastTimestamp == 0 {
            windowStart = now
            sessionStart = now
            return
        }

        let delta = now - lastTimestamp
        if delta > 0 { worstInWindow = max(worstInWindow, delta) }
        frameCount += 1
        totalFrames += 1

        if sessionStart > 0, now > sessionStart {
            averageFPS = (Double(totalFrames) / (now - sessionStart)).rounded()
        }

        let elapsed = now - windowStart
        guard elapsed >= 0.25 else { return }

        let instantFPS = Double(frameCount) / elapsed
        frameCount = 0
        windowStart = now

        let smoothed = fps == 0 ? instantFPS : fps * 0.6 + instantFPS * 0.4
        fps = (smoothed).rounded()
        worstFrameMS = (worstInWindow * 1000).rounded()
        worstInWindow = 0
        measuredRate = Self.nearestRate(for: instantFPS)
    }

    static func nearestRate(for fps: Double) -> Int {
        let candidates = [30, 60, 90, 120]
        return candidates.min(by: { abs(Double($0) - fps) < abs(Double($1) - fps) }) ?? 60
    }
}

