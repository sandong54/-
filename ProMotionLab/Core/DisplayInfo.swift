import UIKit
import Darwin

/// 读取当前设备的画布尺寸、刷新率能力等公开信息。
/// 注意：iOS 没有公开 API 能“设置”刷新率，这里只负责读取。
enum DisplayInfo {

    static var activeScreen: UIScreen {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let active = scenes.first(where: { $0.activationState == .foregroundActive }) {
            return active.screen
        }
        if let any = scenes.first { return any.screen }
        return UIScreen.main
    }

    static var scale: CGFloat { activeScreen.scale }
    static var pointSize: CGSize { activeScreen.bounds.size }

    static var pixelWidth: Int { Int((pointSize.width * scale).rounded()) }
    static var pixelHeight: Int { Int((pointSize.height * scale).rounded()) }

    static var canvasText: String {
        "\(Theme.number(pixelWidth)) × \(Theme.number(pixelHeight))"
    }

    /// ProMotion 机型返回 120，其余返回 60。
    static var maximumFramesPerSecond: Int { activeScreen.maximumFramesPerSecond }
    static var supportsProMotion: Bool { maximumFramesPerSecond > 60 }

    static var nativeScale: CGFloat { activeScreen.nativeScale }

    // MARK: - 机型标识

    static var machineIdentifier: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        var identifier = ""
        for child in mirror.children {
            guard let value = child.value as? Int8, value != 0 else { continue }
            identifier.append(Character(UnicodeScalar(UInt8(bitPattern: value))))
        }
        return identifier
    }

    static var marketingName: String {
        let id = machineIdentifier
        if let name = modelMap[id] { return name }
        if id.hasPrefix("iPhone") { return "iPhone (\(id))" }
        if id.hasPrefix("iPad") { return "iPad (\(id))" }
        return UIDevice.current.model
    }

    private static let modelMap: [String: String] = [
        // iPhone 16 系列
        "iPhone17,1": "iPhone 16 Pro",
        "iPhone17,2": "iPhone 16 Pro Max",
        "iPhone17,3": "iPhone 16",
        "iPhone17,4": "iPhone 16 Plus",
        "iPhone17,5": "iPhone 16e",
        // iPhone 15 系列
        "iPhone16,1": "iPhone 15 Pro",
        "iPhone16,2": "iPhone 15 Pro Max",
        "iPhone15,4": "iPhone 15",
        "iPhone15,5": "iPhone 15 Plus",
        // iPhone 14 系列
        "iPhone15,2": "iPhone 14 Pro",
        "iPhone15,3": "iPhone 14 Pro Max",
        "iPhone14,7": "iPhone 14",
        "iPhone14,8": "iPhone 14 Plus",
        // iPhone 13 系列
        "iPhone14,2": "iPhone 13 Pro",
        "iPhone14,3": "iPhone 13 Pro Max",
        "iPhone14,4": "iPhone 13 mini",
        "iPhone14,5": "iPhone 13",
        // iPhone 12 系列
        "iPhone13,1": "iPhone 12 mini",
        "iPhone13,2": "iPhone 12",
        "iPhone13,3": "iPhone 12 Pro",
        "iPhone13,4": "iPhone 12 Pro Max",
        // 更早机型
        "iPhone12,1": "iPhone 11",
        "iPhone12,3": "iPhone 11 Pro",
        "iPhone12,5": "iPhone 11 Pro Max",
        "iPhone12,8": "iPhone SE (2nd)",
        "iPhone11,2": "iPhone XS",
        "iPhone11,4": "iPhone XS Max",
        "iPhone11,6": "iPhone XS Max",
        "iPhone11,8": "iPhone XR",
        "iPhone10,3": "iPhone X",
        "iPhone10,6": "iPhone X",
        "iPhone10,1": "iPhone 8",
        "iPhone10,2": "iPhone 8 Plus",
        "iPhone10,4": "iPhone 8",
        "iPhone10,5": "iPhone 8 Plus"
    ]
}
