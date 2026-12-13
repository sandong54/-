"""生成 1024x1024 的 App 图标：深色底 + 紫色光晕 + 120Hz 字样。"""
from PIL import Image, ImageDraw, ImageFont
import math, os

S = 1024
img = Image.new("RGB", (S, S), (9, 9, 12))
d = ImageDraw.Draw(img)

# 径向紫色光晕
cx, cy = S * 0.5, S * 0.46
for r in range(760, 0, -2):
    t = 1.0 - r / 760.0
    a = max(0.0, min(1.0, (t ** 2.4)))
    col = (
        int(9 + (150 - 9) * a),
        int(9 + (70 - 9) * a),
        int(12 + (235 - 12) * a),
    )
    d.ellipse([cx - r, cy - r * 1.05, cx + r, cy + r * 1.05], fill=col)

# 轻微暗角
vig = Image.new("L", (S, S), 0)
vd = ImageDraw.Draw(vig)
for r in range(700, 0, -4):
    t = r / 700.0
    vd.ellipse([cx - r * 1.25, cy - r * 1.25, cx + r * 1.25, cy + r * 1.25],
               fill=int(90 * (1 - t) ** 1.5))
img = Image.composite(Image.new("RGB", (S, S), (5, 5, 8)), img, vig.point(lambda v: v))
d = ImageDraw.Draw(img)

def load_font(names, size):
    for n in names:
        p = os.path.join(r"C:\Windows\Fonts", n)
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

f_big = load_font(["segoeuib.ttf", "arialbd.ttf", "calibrib.ttf"], 360)
f_small = load_font(["segoeuib.ttf", "arialbd.ttf"], 118)

def draw_center(text, font, y, fill):
    box = d.textbbox((0, 0), text, font=font)
    w = box[2] - box[0]
    h = box[3] - box[1]
    d.text(((S - w) / 2 - box[0], y - box[1] - h * 0.0), text, font=font, fill=fill)

# 顶部弧线（速度表盘意象）
bbox = [S * 0.22, S * 0.06, S * 0.78, S * 0.56]
d.arc(bbox, start=205, end=335, fill=(168, 107, 245), width=13)

draw_center("120", f_big, S * 0.30, (250, 250, 252))

# Hz 标签
box = d.textbbox((0, 0), "Hz", font=f_small)
w = box[2] - box[0]
d.text(((S - w) / 2 - box[0], S * 0.66), "Hz", font=f_small, fill=(176, 124, 248))

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "icon-1024.png")
img.save(out, "PNG")
print("saved", out, img.size)
