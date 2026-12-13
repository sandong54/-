"""离线校验工程文件，尽量在 CI 之前把低级错误挡掉。"""
import json, plistlib, re, sys, os

root = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(root)  # 项目根

errors, warns, oks = [], [], []

# 1) Info.plist
p = os.path.join(root, "Support", "Info.plist")
try:
    with open(p, "rb") as f:
        info = plistlib.load(f)
    oks.append(f"Info.plist 解析成功，{len(info)} 个键")
    for k in ["CFBundleIdentifier", "CFBundleExecutable", "CFBundleVersion",
              "CFBundleShortVersionString", "CADisableMinimumFrameDurationOnPhone"]:
        if k not in info:
            errors.append(f"Info.plist 缺少 {k}")
    if info.get("CADisableMinimumFrameDurationOnPhone") is not True:
        errors.append("CADisableMinimumFrameDurationOnPhone 必须为 true")
except Exception as e:
    errors.append(f"Info.plist 解析失败: {e}")

# 2) 所有 asset catalog JSON
for dirpath, _, files in os.walk(os.path.join(root, "ProMotionLab")):
    for fn in files:
        if fn == "Contents.json":
            fp = os.path.join(dirpath, fn)
            try:
                json.load(open(fp, encoding="utf-8"))
                oks.append(f"JSON OK: {os.path.relpath(fp, root)}")
            except Exception as e:
                errors.append(f"JSON 非法 {os.path.relpath(fp, root)}: {e}")

# 3) 图标
icon = os.path.join(root, "ProMotionLab", "Assets.xcassets", "AppIcon.appiconset", "icon-1024.png")
if os.path.exists(icon):
    with open(icon, "rb") as f:
        head = f.read(33)
    if head[:8] == b"\x89PNG\r\n\x1a\n":
        w = int.from_bytes(head[16:20], "big"); h = int.from_bytes(head[20:24], "big")
        color_type = head[25]
        oks.append(f"图标 {w}x{h}, color_type={color_type}")
        if (w, h) != (1024, 1024):
            errors.append(f"图标必须是 1024x1024，现在是 {w}x{h}")
        if color_type in (4, 6):
            errors.append("图标带 alpha 通道，App Store / 部分签名工具会拒收")
        if "icon-1024.png" not in open(os.path.join(root, "ProMotionLab", "Assets.xcassets",
                                                    "AppIcon.appiconset", "Contents.json"),
                                       encoding="utf-8").read():
            errors.append("AppIcon Contents.json 没有引用 icon-1024.png")
    else:
        errors.append("图标不是 PNG")
else:
    errors.append("缺少 icon-1024.png")

# 4) YAML（有 pyyaml 就校验）
try:
    import yaml
    for rel in ["project.yml", ".github/workflows/build-ipa.yml"]:
        fp = os.path.join(root, rel)
        try:
            doc = yaml.safe_load(open(fp, encoding="utf-8"))
            oks.append(f"YAML OK: {rel}")
            if rel == "project.yml":
                t = doc.get("targets", {}).get("ProMotionLab", {})
                if t.get("settings", {}).get("base", {}).get("INFOPLIST_FILE") != "Support/Info.plist":
                    errors.append("project.yml 的 INFOPLIST_FILE 不对")
                if "ProMotionLab" not in (doc.get("schemes") or {}):
                    errors.append("project.yml 没有声明 schemes，CI 会找不到 -scheme")
        except Exception as e:
            errors.append(f"YAML 非法 {rel}: {e}")
except ImportError:
    warns.append("没有 pyyaml，跳过 YAML 校验")

# 5) Swift 括号平衡 + 关键 API 检查
for dirpath, _, files in os.walk(os.path.join(root, "ProMotionLab")):
    for fn in files:
        if not fn.endswith(".swift"):
            continue
        fp = os.path.join(dirpath, fn)
        src = open(fp, encoding="utf-8").read()
        rel = os.path.relpath(fp, root)
        depth = 0
        in_str = False
        prev = ""
        for ch in src:
            if ch == '"' and prev != "\\":
                in_str = not in_str
            if not in_str:
                if ch == "{": depth += 1
                elif ch == "}": depth -= 1
            prev = ch
        if depth != 0:
            errors.append(f"{rel} 花括号不平衡: {depth}")
        if "@objc" in src and "NSObject" not in src:
            errors.append(f"{rel} 用了 @objc 但类没继承 NSObject")
        if "presentationBackground" in src:
            errors.append(f"{rel} 用了 iOS 16.4+ 独有 API")

oks.append("Swift 文件括号平衡检查通过")

print("=" * 60)
for o in oks:
    print("  [OK]  " + o)
for w in warns:
    print("  [WARN] " + w)
for e in errors:
    print("  [ERR] " + e)
print("=" * 60)
print(f"{len(oks)} OK / {len(warns)} WARN / {len(errors)} ERR")
sys.exit(1 if errors else 0)
