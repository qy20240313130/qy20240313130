# -*- coding: utf-8 -*-
"""把模拟器真实截图整理成报告与 README 使用的配图。

运行：python docs/make_report_figs.py
依赖：Pillow
"""
import os
from PIL import Image, ImageDraw, ImageFont

BASE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.path.join(BASE, "screenshots")
FIGS = os.path.join(BASE, "figs")
FONT = r"C:\Windows\Fonts\msyh.ttc"


def font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT, size)


def load(name: str) -> Image.Image:
    return Image.open(os.path.join(SHOTS, name)).convert("RGB")


def to_png(src: str, dst: str) -> None:
    img = load(src)
    img.save(os.path.join(SHOTS, dst), optimize=True)
    print("saved", dst, img.size)


def panel(img: Image.Image, width: int) -> Image.Image:
    ratio = width / img.width
    return img.resize((width, int(img.height * ratio)), Image.LANCZOS)


def composite_ui() -> None:
    shots = [("01-summary.png", "① 收支汇总"), ("02-add.png", "② 记一笔"), ("03-list.png", "③ 全部记录")]
    width = 520
    gap = 36
    top = 90
    panels = [panel(load(s), width) for s, _ in shots]
    height = max(p.height for p in panels)
    canvas = Image.new("RGB", (width * 3 + gap * 2 + 40, top + height + 30), "white")
    draw = ImageDraw.Draw(canvas)
    for i, (p, (_, title)) in enumerate(zip(panels, shots)):
        x = 20 + i * (width + gap)
        canvas.paste(p, (x, top))
        tw = draw.textlength(title, font=font(34))
        draw.text((x + (width - tw) / 2, 26), title, font=font(34), fill="#1F2329")
    canvas.save(os.path.join(FIGS, "fig_ui_real.png"), optimize=True)
    print("saved fig_ui_real.png", canvas.size)


def composite_restore() -> None:
    a = panel(load("04-restore-a.png"), 560)
    b = panel(load("04-restore-b.png"), 560)
    gap = 40
    top = 80
    canvas = Image.new("RGB", (560 * 2 + gap + 40, top + max(a.height, b.height) + 30), "white")
    draw = ImageDraw.Draw(canvas)
    for i, (p, title) in enumerate([(a, "重启前"), (b, "强制结束进程并重启后")]):
        x = 20 + i * (560 + gap)
        canvas.paste(p, (x, top))
        tw = draw.textlength(title, font=font(30))
        draw.text((x + (560 - tw) / 2, 24), title, font=font(30), fill="#1F2329")
    canvas.save(os.path.join(FIGS, "fig_restore_real.png"), optimize=True)
    print("saved fig_restore_real.png", canvas.size)


if __name__ == "__main__":
    os.makedirs(SHOTS, exist_ok=True)
    os.makedirs(FIGS, exist_ok=True)
    to_png("sum4.jpeg", "01-summary.png")
    to_png("02-add.jpeg", "02-add.png")
    to_png("list8.jpeg", "03-list.png")
    to_png("restoreA2.jpeg", "04-restore-a.png")
    to_png("restoreB2.jpeg", "04-restore-b.png")
    to_png("list3.jpeg", "05-error.png")
    to_png("edit1.jpeg", "06-edit.png")
    composite_ui()
    composite_restore()
