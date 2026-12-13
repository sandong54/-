import Foundation

struct DevicePreset: Identifiable, Hashable {
    let id: String
    let name: String
    let width: Int
    let height: Int
    let refreshRate: Int

    var isProMotion: Bool { refreshRate >= 120 }

    var resolutionText: String {
        "\(Theme.number(width)) × \(Theme.number(height)) · \(refreshRate)Hz"
    }

    /// 当前设备是否正好是这块屏
    var matchesCurrentDevice: Bool {
        width == DisplayInfo.pixelWidth && height == DisplayInfo.pixelHeight
    }
}

extension DevicePreset {
    static let all: [DevicePreset] = [
        .init(id: "8plus",    name: "iPhone 8 Plus",                    width: 1242, height: 2208, refreshRate: 60),
        .init(id: "xsmax",    name: "iPhone Xs Max / 11 Pro Max",       width: 1242, height: 2688, refreshRate: 60),
        .init(id: "mini",     name: "iPhone 12/13 mini",                width: 1080, height: 2340, refreshRate: 60),
        .init(id: "12_13",    name: "iPhone 12/13/14 / 13 Pro",         width: 1170, height: 2532, refreshRate: 60),
        .init(id: "13pm",     name: "iPhone 13 Pro Max / 14 Plus",      width: 1284, height: 2778, refreshRate: 120),
        .init(id: "14pro",    name: "iPhone 14 Pro / 15 / 16 Pro",      width: 1179, height: 2556, refreshRate: 120),
        .init(id: "15pm",     name: "iPhone 14/15 Pro Max / 16 Plus",   width: 1290, height: 2796, refreshRate: 120),
        .init(id: "16pm",     name: "iPhone 16 Pro Max",                width: 1320, height: 2868, refreshRate: 120)
    ]

    static var matchedWithCurrent: DevicePreset? {
        all.first { $0.matchesCurrentDevice }
    }
}
