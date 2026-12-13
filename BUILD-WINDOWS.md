# 在 Windows 上打包成 IPA

> **先说清楚**：这台 Windows 机器上没有 iOS SDK（`xcodebuild` / `swift` / `xcrun` 全都没有），而 IPA 里的 `.app` 是 arm64 的 Mach-O，必须用 Apple 的工具链编译。所以**IPA 不能在 Windows 本地生成**，只能借一台 macOS 机器，或者用云端的 macOS 跑一次。

下面这条路线不需要你买 Mac，用 GitHub 的免费 macOS 机器，删删点点 5 分钟出包。

---

## 方案 A：GitHub Actions（推荐，零成本）

### 第 1 步：建仓库

1. 打开 <https://github.com/new>
2. Repository name 随便填，比如 `promotion-lab`
3. 选 **Public**（Public 仓库的 Actions 分钟数免费且不限量；Private 每月只有 2000 分钟，也够用）
4. 不要勾 Add README / .gitignore，直接 **Create repository**

### 第 2 步：把项目传上去

在新建的空仓库页面点 **uploading an existing file**（或 Add file → Upload files）。

把 `promotion-120hz` 文件夹**里面的内容**全选，拖进浏览器：

```
├── .github/
├── ProMotionLab/
├── Support/
├── preview/
├── tools/
├── project.yml
├── README.md
└── .gitignore
```

> ⚠️ 两个坑：
> 1. 要拖**文件夹里的东西**，不要把 `promotion-120hz` 这层文件夹本身拖进去，否则路径会多一层，工作流找不到 `project.yml`。
> 2. `.github` 是点开头的目录。如果拖拽后它没上去（Commit 后看不到这个目录），就手动补：**Add file → Create new file**，文件名填 `.github/workflows/build-ipa.yml`，把仓库里这个文件的内容粘进去，Commit。

传完点 **Commit changes**。

### 第 3 步：跑构建

1. 点仓库顶部的 **Actions** 标签
2. 左侧选 **Build unsigned IPA** → 右边 **Run workflow** → 绿色按钮
3. 等 3~6 分钟，状态变成绿勾

### 第 4 步：下载 IPA

点进这次运行记录，页面**最底下**的 **Artifacts** 区域：

- `ProMotionLab-unsigned-ipa.zip` → 下载 → 解压 → 得到 `ProMotionLab-unsigned.ipa`

这个 IPA 是**未签名**的，Sideloadly / 爱思 会用自己的证书重签。

### 第 5 步：自签装进手机

你机器上已经有 Apple 的驱动（`Apple Mobile Device Support` 检测到了），直接用 Sideloadly 最省事：

1. 下载 <https://sideloadly.io/>（Windows 版）
2. 手机连电脑，手机上点「信任此电脑」
3. 把 `.ipa` 拖进 Sideloadly 窗口
4. `Apple account` 填你的 Apple ID 邮箱（免费账号即可）
5. 点 **Start**，输入 Apple ID 密码（如果开了双重认证，用 App 专用密码）
6. 装完后在手机上：**设置 → 通用 → VPN 与设备管理 → 信任** 你的开发者证书
7. iOS 16 及以上还要开开发者模式：**设置 → 隐私与安全性 → 开发者模式 → 打开 → 重启手机**

> 免费 Apple ID 的限制：**7 天过期**、同时最多 3 个自签 App、证书 1 年重置一次。到期重新用 Sideloadly 签一遍即可。

---

## 方案 B：借一台 Mac（最省心）

把整个 `promotion-120hz` 文件夹拷过去，然后：

```bash
brew install xcodegen
cd promotion-120hz
xcodegen generate
open ProMotionLab.xcodeproj
```

Xcode 里选你的 Team，插上手机 ⌘R 直接装。要 IPA 就 `Product → Archive → Distribute App → Development`。

---

## 方案 C：只想要个 IPA，不想碰 GitHub

爱思助手（i4Tools）自带「IPA 签名」功能，但**它不能编译源码**，只能给现成的 IPA 重签。所以还是得先走方案 A 或 B 拿到 `.ipa`。

网上那种「在线 iOS 打包」服务同理，本质都是云端 macOS + 你的证书。

---

## 构建失败了怎么办

最常见就三种：

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `xcodegen: command not found` | brew 装失败 | 重跑一次 workflow，通常是网络抖动 |
| `scheme ProMotionLab not found` | `.github` 没传上去，或 `project.yml` 路径不对 | 检查仓库根目录有没有 `project.yml` |
| `No such module 'UIKit'` / 编译报错 | 源码问题 | 把 Actions 日志最后 50 行发我，我改 |

另外：如果你的手机是 **iOS 15**，把 `project.yml` 里两处 `"16.0"` 改成 `"15.0"` 再跑。iOS 16 及以上不用动。

---

## 装好之后怎么确认 120Hz

1. 打开 App → 底部「工具箱」
2. 「屏幕上限」显示 **120 Hz** 说明识别正确（60 说明这台机器不是 ProMotion）
3. 点「开始测量」，波形应该非常顺滑
4. 回「显示」页选 120 → 「应用刷新率」，结果页「实测平均」接近 118~120 就对了

> 记住：这只证明**这个 App 自己**跑满了 120fps。桌面和其他 App 仍然是系统自适应调度，这是 iOS 的规则，任何未越狱的 IPA 都改不了。
