# 高刷实验室 · ProMotionLab

一个把截图里的界面真正写出来的 iOS App：SwiftUI 原生界面 + 用 `CADisplayLink` **实测**真实帧率，能编译、能打包成 IPA、能装到手机上跑。

但有一件事必须先说清楚——

> **沙盒里的 IPA 不可能「系统级强开 120Hz」。** 这不是代码没写对，是 iOS 的权限模型决定的。下面把原因、以及截图里那类工具到底靠什么工作，一次讲透。

![界面预览](preview/screenshot.png)

---

## 一、能做什么，不能做什么

| 能力 | 本项目 | 说明 |
| --- | --- | --- |
| 读取屏幕刷新率上限 | ✅ | `UIScreen.maximumFramesPerSecond` |
| 让 App 自己跑满 120fps | ✅ | `CADisableMinimumFrameDurationOnPhone` + `CADisplayLink` |
| 实测真实帧率 / 掉帧 | ✅ | 逐帧时间戳统计，波形实时绘制 |
| 对齐目标机型的画布比例 | ✅ | 预设列表 + 选中的目标机型 |
| 改写系统分辨率 | ❌ | 需要写 `/var/mobile` 与 SpringBoard 配置 |
| 全局锁死 120Hz | ❌ | 没有公开 API，需要私有接口或内核漏洞 |

**如果只想要"我的 App / 游戏能跑 120 帧"** —— 这个项目就是完整答案。
**如果想让整个系统（桌面、微信、设置）永远 120Hz** —— 见第三节，那条路只有越狱。

---

## 二、为什么 IPA 做不到系统级强开

### 1. 刷新率不是 App 能碰的东西

iOS 上屏幕刷新率由**显示驱动 + SpringBoard（负责合成整个桌面）+ 面板自身**共同决定。公开 API 里根本不存在 `setRefreshRate` 这种接口：

- `UIScreen.maximumFramesPerSecond` 是**只读**的，只能告诉你上限是 120。
- `UIScreen.currentMode` 在 iPhone 上是 `nil`，拿不到当前模式。
- 没有 `preferredRefreshRate`、没有 `UIWindowScene` 级别的刷新率偏好。

App 唯一能影响的是**自己这一层渲染的帧率上限**，也就是下面这个键。

### 2. 唯一的公开开关：`CADisableMinimumFrameDurationOnPhone`

```xml
<key>CADisableMinimumFrameDurationOnPhone</key>
<true/>
```

不写这个键，iPhone 上 App 的渲染会被系统压在 60fps；写了之后，配合 iOS 15+ 的

```swift
displayLink.preferredFrameRateRange = CAFrameRateRange(minimum: 120, maximum: 120, preferred: 120)
```

App 才能真的以 120fps 出帧。**注意它的作用域仅限本 App**，对桌面、对其他 App、对系统动画一律无效。

### 3. ProMotion 的"降频"不是 bug

iPhone 13 Pro 之后的面板是 10–120Hz 自适应。画面静止时系统会主动降到 10/24Hz 省电，手指一动立刻回到 120Hz。很多人以为"没锁住 120"，其实这是设计行为，任何工具都改不了——除非直接改显示驱动的行为。

### 4. 要动系统，只有两条路

| 路线 | 代表 | 适用 | 现状 |
| --- | --- | --- | --- |
| 越狱 | palera1n / Dopamine | 特定旧版本 | 插件可改分辨率、锁刷新率 |
| 内核漏洞 | MacDirtyCow | iOS 14.0–16.1.2 | 可写系统 plist、改画布 |
| 内核漏洞 | KFD（kfd / PhysPuppet / Landa） | iOS 16.0–16.5 | 部分支持改显示配置 |
| — | — | iOS 17 / 18 / 26 | **没有公开的可用漏洞** |

你截图里那个工具（`当前画布 / 原始配置备份 / 守护进程 / 极速 / 清理` 这一整套标签）就是典型的**漏洞型系统修改工具**界面：它要做的第一件事是"备份原始配置"，因为接下来的操作会把 `com.apple.springboard.plist`、`/var/mobile/Library/Preferences` 里的显示配置改掉，改坏了要靠备份回滚。

它的"整机预设"里那一串 `1242×2208 / 1170×2532 / 1320×2868`，是直接把系统画布改成另一台机器的分辨率——这需要 `_setScale`、`_setMainScreenSize` 之类的私有方法，普通 App 连符号都链接不到。

**所以：那个 App 在你的机器上大概率也无效**（除非你的系统正好落在有漏洞的版本区间，并且它内置了对应的利用代码）。这类工具在 iOS 17+ 上基本只剩一个界面。

---

## 三、这个项目实际做了什么

`preview/index.html` 是**和截图 1:1 的界面预览**（双击就能打开，纯前端，无依赖）。
`ProMotionLab/` 是同一套界面的 **SwiftUI 原生实现**，功能如下：

- **状态卡**：读取当前画布像素尺寸、刷新率上限、配置备份状态。
- **整机预设**：8 个机型，120Hz 机型右侧带闪电图标，本机自动打「本机」标记，点选切换目标画布。
- **刷新率**：60 / 90 / 120 分段选择器，带弹簧动画。
- **应用刷新率**：点击后真的跑 2 秒测量——启动 `CADisplayLink`，按选定档位请求帧率，统计平均帧率与最差帧间隔，然后弹出结果页（环形仪表盘 + 结论 + 明细）。
  - 屏幕只有 60Hz → 明确告诉你"这块屏物理上限就是 60Hz"；
  - 能跑满 → 告诉你"已跑满 120Hz"，并解释 ProMotion 静止降频；
  - 跑不满 → 给出排查项（Info.plist 键、低电量模式、录屏）。
- **工具箱**：实时帧率表，波形由 `TimelineView(.animation)` + `Canvas` 逐帧驱动，掉帧肉眼可见。
- **设置**：设备信息、能力边界说明。
- **其他标签**（美化 / 守护进程 / 极速 / 清理）：保留界面，明确标注"需要系统级权限"。

所有测量都是真实测量，没有任何硬编码的假数字。

---

## 四、目录结构

```
promotion-120hz/
├── project.yml                  # XcodeGen 工程描述
├── Support/Info.plist           # 含 CADisableMinimumFrameDurationOnPhone
├── ProMotionLab/
│   ├── ProMotionLabApp.swift
│   ├── Core/
│   │   ├── Theme.swift          # 配色
│   │   ├── DisplayInfo.swift    # 画布 / 上限 / 机型识别
│   │   ├── DevicePreset.swift   # 8 个机型预设
│   │   └── FPSMonitor.swift     # CADisplayLink 帧率统计
│   ├── Views/
│   │   ├── RootView.swift       # 自定义 7 段标签栏
│   │   ├── DisplayView.swift    # 主界面（对应截图）
│   │   ├── ApplyResultSheet.swift
│   │   ├── FPSMeterView.swift   # 实时帧率表
│   │   ├── SettingsView.swift
│   │   ├── PlaceholderView.swift
│   │   ├── CustomTabBar.swift
│   │   └── Components.swift
│   └── Assets.xcassets/         # App 图标（1024）
├── preview/index.html           # 浏览器预览（同款界面）
├── tools/make_icon.py           # 图标生成脚本
└── .github/workflows/build-ipa.yml
```

---

## 五、构建 IPA

> **手上只有 Windows？** 看 [BUILD-WINDOWS.md](BUILD-WINDOWS.md)：用 GitHub Actions 的免费 macOS 机器出包，全程不用 Mac，5 分钟拿到 `.ipa`。
>
> 环境要求：macOS + Xcode 15 及以上（或直接用 GitHub Actions，见方式二）。

### 方式一：本地 Xcode

```bash
brew install xcodegen
cd promotion-120hz
xcodegen generate
open ProMotionLab.xcodeproj
```

在 Xcode 里选好你的开发者账号（Signing & Capabilities → Team），连上手机 ⌘R 即可。
要出 IPA：`Product → Archive → Distribute App → Ad Hoc / Development`。

### 方式二：GitHub Actions 出免签 IPA（无需 Mac）

把这个目录作为仓库根目录推上去，Actions 会自动跑（也可以手动 `workflow_dispatch`）。
产物：`ProMotionLab-unsigned.ipa`，下载后在 **Actions 页面 → Artifacts** 里。

免签 IPA 需要自己签名才能装：

| 工具 | 说明 |
| --- | --- |
| **Sideloadly** | Windows/macOS 都能用，填 Apple ID 自动签 7 天 |
| **AltStore / SideStore** | 手机端自签，需要一台常开的电脑或服务器 |
| **TrollStore** | 仅特定版本，免签永久安装 |
| **企业证书** | 自己想办法，注意风险 |

### 方式三：纯命令行

```bash
xcodebuild -project ProMotionLab.xcodeproj -scheme ProMotionLab \
  -configuration Release -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO build

mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/ProMotionLab.app Payload/
zip -qry ProMotionLab.ipa Payload
```

---

## 六、只有一个键是关键的

`Support/Info.plist`：

```xml
<key>CADisableMinimumFrameDurationOnPhone</key>
<true/>
```

删掉它，App 在 iPhone 上就只剩 60fps，其他代码写得再漂亮也没用。这是苹果给游戏的"高刷许可证"。

配套的代码在 `FPSMonitor.swift`：

```swift
link.preferredFrameRateRange = CAFrameRateRange(
    minimum: Float(target), maximum: Float(target), preferred: Float(target)
)
```

---

## 七、真机上怎么确认 120Hz 生效

1. 装好后进「工具箱」，看「屏幕上限」是不是 120。
2. 点「开始测量」，波形应该非常顺滑；60Hz 设备上同一段波形会明显发涩。
3. 主界面 → 选 120 → 「应用刷新率」，结果页的「实测平均」应该接近 118–120。
4. 如果你开了低电量模式 / 录屏，帧率会被压到 60，这属于系统行为。

---

## 八、风险与合规

- 本项目**不包含任何漏洞利用代码**，也不调用私有 API，提交 App Store 审核不会被拒（虽然它没什么商业价值）。
- 如果你去找第三方的"强开 120Hz"越狱插件：改显示配置有概率导致**白苹果 / 需要重刷系统**，且会失去保修与系统更新能力。真要玩，先备份。
- 截图里那类工具常要求"信任企业证书"，这等于把设备控制权交给陌生人，谨慎。

---

## License

MIT。仅供学习与设备自检。
