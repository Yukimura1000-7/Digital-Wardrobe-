#!/usr/bin/env python3
"""Render a short, silent Atelier Wardrobe motion card.

Everything is generated locally with Pillow + FFmpeg; no paid video API is used.
Run from the repository root:

    python3 docs/video/generate_promo.py
"""

from __future__ import annotations

import math
import os
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / "docs" / "video" / "assets"
FONT_DIR = ROOT / "frontend" / "assets" / "fonts"
OUT_DIR = ROOT / "docs" / "video"
FRAMES = OUT_DIR / "frames"

W = H = 1080
FPS = 30
DURATION = 28.0

CREAM = (246, 240, 230)
PAPER = (255, 250, 242)
INK = (29, 24, 19)
MUTED = (123, 112, 99)
TERRACOTTA = (217, 95, 59)
TERRACOTTA_DARK = (172, 57, 38)
BUTTER = (233, 185, 73)
SAGE = (123, 141, 104)


def font(size: int, weight: str = "SemiBold", serif: bool = False) -> ImageFont.FreeTypeFont:
    path = FONT_DIR / ("Fraunces-Variable.ttf" if serif else "Manrope-Variable.ttf")
    f = ImageFont.truetype(str(path), size)
    try:
        f.set_variation_by_name(weight)
    except Exception:
        pass
    return f


def ease(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def apply_alpha(layer: Image.Image, factor: float) -> Image.Image:
    """Fade an RGBA layer without turning its transparent pixels black."""
    factor = max(0.0, min(1.0, factor))
    if factor >= 1.0:
        return layer
    alpha = layer.getchannel("A").point(lambda p: int(p * factor))
    layer.putalpha(alpha)
    return layer


def fade(t: float, start: float, end: float) -> float:
    if t <= start:
        return 0.0
    if t >= end:
        return 1.0
    return ease((t - start) / (end - start))


def gradient(size: int, top, bottom) -> Image.Image:
    yy = np.linspace(0, 1, size, dtype=np.float32)[:, None, None]
    top_arr = np.array(top, dtype=np.float32)
    bottom_arr = np.array(bottom, dtype=np.float32)
    rgb = top_arr * (1 - yy) + bottom_arr * yy
    rgb = np.repeat(rgb, size, axis=1).astype(np.uint8)
    return Image.fromarray(rgb, "RGB").convert("RGBA")


def radial(size: int, color, alpha: float, cx: float, cy: float, radius: float) -> Image.Image:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    d = np.sqrt(((xx - cx * size) / (radius * size)) ** 2 + ((yy - cy * size) / (radius * size)) ** 2)
    a = np.clip(1 - d, 0, 1) ** 2 * alpha
    rgba = np.zeros((size, size, 4), dtype=np.uint8)
    rgba[..., 0] = color[0]
    rgba[..., 1] = color[1]
    rgba[..., 2] = color[2]
    rgba[..., 3] = (a * 255).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def grain(size: int, amount: int = 6) -> Image.Image:
    rng = np.random.default_rng(7)
    noise = rng.integers(0, 255, (size, size), dtype=np.uint8)
    rgba = np.zeros((size, size, 4), dtype=np.uint8)
    rgba[..., 0] = noise
    rgba[..., 1] = noise
    rgba[..., 2] = noise
    rgba[..., 3] = amount
    return Image.fromarray(rgba, "RGBA")


DARK_BG = gradient(H, (32, 26, 21), (13, 11, 9))
LIGHT_BG = gradient(H, (250, 244, 234), (242, 232, 219))
CREAM_BG = gradient(H, (246, 236, 223), (255, 250, 242))
GRAIN = grain(W, 5)
DARK_GLOW = radial(W, TERRACOTTA, 0.22, 0.82, 0.18, 0.55)
LIGHT_GLOW = radial(W, TERRACOTTA, 0.10, 0.8, 0.15, 0.7)
SAGE_GLOW = radial(W, SAGE, 0.10, 0.1, 0.9, 0.6)


def background(dark: bool) -> Image.Image:
    base = (DARK_BG if dark else LIGHT_BG).copy()
    base = Image.alpha_composite(base, DARK_GLOW if dark else LIGHT_GLOW)
    base = Image.alpha_composite(base, SAGE_GLOW)
    return Image.alpha_composite(base, GRAIN)


def tracked(draw: ImageDraw.ImageDraw, text: str, xy, f, fill, tracking: float = 0, anchor: str = "lt"):
    x, y = xy
    widths = [draw.textlength(ch, font=f) for ch in text]
    total = sum(widths) + tracking * max(0, len(text) - 1)
    if anchor.startswith("m"):
        x -= total / 2
    elif anchor.startswith("r"):
        x -= total
    for ch, w in zip(text, widths):
        draw.text((x, y), ch, font=f, fill=fill)
        x += w + tracking
    return total


def text_layer(size, lines, xy, f, fill, spacing=6, alpha=255, anchor="lt"):
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = xy
    for line in lines:
        if anchor.startswith("m"):
            d.text((x, y), line, font=f, fill=fill + (alpha,), anchor="mt")
        else:
            d.text((x, y), line, font=f, fill=fill + (alpha,), anchor="lt")
        y += f.size + spacing
    return layer


def logo_tile(size: int = 420) -> Image.Image:
    tile = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), radius=int(size * 0.24), fill=255)
    grad = gradient(size, TERRACOTTA, TERRACOTTA_DARK)
    tile.paste(grad, (0, 0), mask)

    # Subtle inner border.
    border = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(border).rounded_rectangle(
        (int(size * 0.04), int(size * 0.04), size - int(size * 0.04), size - int(size * 0.04)),
        radius=int(size * 0.2),
        outline=(255, 247, 236, 32),
        width=max(2, int(size * 0.006)),
    )
    tile = Image.alpha_composite(tile, border)

    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    ink = (255, 247, 236, 255)
    stroke = max(5, int(size * 0.036))

    def pt(x, y):
        return x * size, y * size

    def line(points):
        d.line(points, fill=ink, width=stroke, joint="curve")
        for x, y in (points[0], points[-1]):
            d.ellipse((x - stroke / 2, y - stroke / 2, x + stroke / 2, y + stroke / 2), fill=ink)

    line([pt(0.28, 0.72), pt(0.5, 0.33), pt(0.72, 0.72)])
    line([pt(0.375, 0.575), pt(0.625, 0.575)])

    def cubic(p0, p1, p2, p3, steps=40):
        out = []
        for i in range(steps + 1):
            t = i / steps
            u = 1 - t
            out.append((
                u**3 * p0[0] + 3 * u**2 * t * p1[0] + 3 * u * t**2 * p2[0] + t**3 * p3[0],
                u**3 * p0[1] + 3 * u**2 * t * p1[1] + 3 * u * t**2 * p2[1] + t**3 * p3[1],
            ))
        return out

    hook = [pt(0.5, 0.33), pt(0.5, 0.265)]
    hook += cubic(pt(0.5, 0.265), pt(0.5, 0.225), pt(0.548, 0.205), pt(0.578, 0.228))
    hook += cubic(pt(0.578, 0.228), pt(0.608, 0.252), pt(0.585, 0.286), pt(0.555, 0.286))
    line(hook)

    star = []
    for i in range(8):
        a = (math.pi / 4) * i - math.pi / 2
        r = (0.062 * size) if i % 2 == 0 else (0.062 * size * 0.25)
        star.append((0.785 * size + math.cos(a) * r, 0.235 * size + math.sin(a) * r))
    d.polygon(star, fill=BUTTER + (255,))
    d.ellipse((0.835 * size, 0.295 * size, 0.853 * size, 0.313 * size), fill=BUTTER + (190,))

    tile = Image.alpha_composite(tile, layer)
    return tile


LOGO = logo_tile()


def load_screen(name: str) -> Image.Image:
    img = Image.open(ASSETS / name).convert("RGBA")
    # Window screenshots have transparent padding; trim it to the window bounds.
    bbox = img.getbbox()
    if bbox:
        img = img.crop(bbox)
    return img


SCREENS = {
    "login": load_screen("login.png"),
    "wardrobe": load_screen("wardrobe.png"),
    "moods": load_screen("moods.png"),
    "add": load_screen("add.png"),
}


def screenshot_card(img: Image.Image, base_w: int, base_h: int, zoom: float = 1.0,
                    radius: int = 26) -> Image.Image:
    fitted = ImageOps.fit(img, (base_w, base_h), Image.Resampling.LANCZOS, centering=(0.5, 0.5))
    if zoom != 1.0:
        z_w, z_h = int(base_w * zoom), int(base_h * zoom)
        fitted = ImageOps.fit(fitted, (z_w, z_h), Image.Resampling.LANCZOS)
        left = (z_w - base_w) // 2
        top = (z_h - base_h) // 2
        fitted = fitted.crop((left, top, left + base_w, top + base_h))
    mask = Image.new("L", (base_w, base_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, base_w - 1, base_h - 1), radius=radius, fill=255)
    fitted.putalpha(mask)
    return fitted


def float_chip(draw, xy, text, f, fill=PAPER, ink=INK, padding=(16, 9)):
    x, y = xy
    w = draw.textlength(text, font=f) + padding[0] * 2
    h = f.size + padding[1] * 2
    draw.rounded_rectangle((x, y, x + w, y + h), radius=h / 2, fill=fill + (235,), outline=(255, 255, 255, 30), width=1)
    draw.text((x + padding[0], y + padding[1] - 1), text, font=f, fill=ink + (255,))
    return w, h


def scene_intro(t: float) -> Image.Image:
    frame = background(True)
    e = ease(t)
    # Logo scales in with a soft glow.
    scale = 0.72 + 0.28 * e
    tile = LOGO.resize((int(320 * scale), int(320 * scale)), Image.Resampling.LANCZOS)
    glow = radial(W, TERRACOTTA, 0.32 * e, 0.5, 0.42, 0.5)
    frame = Image.alpha_composite(frame, glow)
    frame.alpha_composite(tile, (W // 2 - tile.width // 2, 210 - tile.height // 2 + int((1 - e) * 20)))

    a = int(255 * fade(t, 0.25, 0.8))
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    tracked(d, "A T E L I E R", (W / 2, 470), font(58, "SemiBold", True), (255, 247, 236), 8, "mt")
    tracked(d, "S M A R T   W A R D R O B E", (W / 2, 545), font(16, "Bold"), (255, 247, 236, 170), 7, "mt")
    d.text((W / 2, 630), "Wear your mood.", font=font(54, "SemiBold", True), fill=(255, 247, 236, 220), anchor="mt")
    d.line((W / 2 - 34, 740, W / 2 + 34, 740), fill=BUTTER + (200,), width=2)
    d.text((W / 2, 780), "A QUIET ATELIER FOR YOUR WARDROBE", font=font(12, "Bold"), fill=(255, 247, 236, 135), anchor="mt")
    apply_alpha(layer, a / 255)
    return Image.alpha_composite(frame, layer)


def scene_screen(t: float, key: str, kicker: str, headline: list[str], sub: str,
                 card_w: int, card_h: int, dark: bool, chip: str | None = None) -> Image.Image:
    frame = background(dark)
    ink = (255, 247, 236) if dark else INK
    muted = (255, 247, 236) if dark else MUTED
    a1 = int(255 * fade(t, 0.02, 0.35))
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    tracked(d, kicker, (84, 92), font(14, "Bold"), (BUTTER if dark else TERRACOTTA) + (a1,), 4, "lt")
    y = 132
    for line in headline:
        d.text((82, y), line, font=font(64, "SemiBold", True), fill=ink + (a1,))
        y += 64
    if sub:
        d.text((84, y + 18), sub, font=font(21, "Regular"), fill=muted + (int(a1 * 0.75),))
    frame = Image.alpha_composite(frame, layer)

    p = ease(max(0.0, min(1.0, (t - 0.1) / 0.9)))
    zoom = 1.02 + 0.035 * p
    card = screenshot_card(SCREENS[key], card_w, card_h, zoom=zoom)
    x = W // 2 - card_w // 2
    y_card = 350 + int((1 - p) * 26)
    frame.alpha_composite(card, (x, y_card))

    if chip:
        ca = int(255 * fade(t, 0.45, 0.75))
        chip_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        cd = ImageDraw.Draw(chip_layer)
        float_chip(cd, (x + 22, y_card - 18), chip, font(13, "Bold"),
                   fill=(255, 247, 236), ink=INK)
        apply_alpha(chip_layer, ca)
        frame = Image.alpha_composite(frame, chip_layer)
    return frame


def scene_login(t: float) -> Image.Image:
    return scene_screen(
        t, "login", "01 / THE ATELIER", ["Your closet.", "Your moods."],
        "A personal wardrobe, curated for the day you are having.",
        760, 532, False, "PERSONAL ATELIER",
    )


def scene_wardrobe(t: float) -> Image.Image:
    return scene_screen(
        t, "wardrobe", "02 / THE WARDROBE", ["Everything you own,", "beautifully sorted."],
        "Pieces, categories and favorite details in one quiet place.",
        810, 567, True, "3 PIECES · 3 CATEGORIES",
    )


def scene_moods(t: float) -> Image.Image:
    frame = scene_screen(
        t, "moods", "03 / THE DAILY EDIT", ["Looks that match", "your mood."],
        "Weather, palette and your own pieces — mixed into one look.",
        810, 567, False, "WEATHER-AWARE",
    )
    return frame


def scene_ai(t: float) -> Image.Image:
    frame = background(False)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = int(255 * fade(t, 0.02, 0.3))
    tracked(d, "04 / PHOTO → OUTFIT", (84, 92), font(14, "Bold"), TERRACOTTA + (a,), 4, "lt")
    d.text((82, 128), "Add by photo.", font=font(68, "SemiBold", True), fill=INK + (a,))
    d.text((84, 218), "Ximilar reads the piece and fills in the details.", font=font(20, "Regular"), fill=MUTED + (a,))
    frame = Image.alpha_composite(frame, layer)

    p = ease(max(0.0, min(1.0, (t - 0.15) / 0.8)))
    photo_size = 500
    photo = Image.open(ASSETS / "shirt.jpg").convert("RGBA")
    photo = ImageOps.fit(photo, (photo_size, photo_size), Image.Resampling.LANCZOS)
    mask = Image.new("L", (photo_size, photo_size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, photo_size - 1, photo_size - 1), radius=34, fill=255)
    photo.putalpha(mask)
    px = W // 2 - photo_size // 2
    py = 330 + int((1 - p) * 22)
    frame.alpha_composite(photo, (px, py))

    # AI scan line.
    scan = (math.sin(t * math.pi * 1.2) * 0.5 + 0.5)
    sy = py + int(scan * photo_size)
    scan_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scan_layer)
    sd.rectangle((px, sy - 2, px + photo_size, sy + 2), fill=BUTTER + (220,))
    sd.rectangle((px, sy - 20, px + photo_size, sy + 20), fill=BUTTER + (22,))
    frame = Image.alpha_composite(frame, scan_layer)

    # Detection brackets.
    bracket = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bracket)
    off, ln = 18, 34
    for cx, cy, dx, dy in [
        (px + 18, py + 18, 1, 1),
        (px + photo_size - 18, py + 18, -1, 1),
        (px + 18, py + photo_size - 18, 1, -1),
        (px + photo_size - 18, py + photo_size - 18, -1, -1),
    ]:
        bd.line((cx, cy, cx + dx * ln, cy), fill=(255, 250, 242, 230), width=3)
        bd.line((cx, cy, cx, cy + dy * ln), fill=(255, 250, 242, 230), width=3)
    frame = Image.alpha_composite(frame, bracket)

    # Chips animate in around the photo.
    chips = [
        ("TOP", (px - 8, py + 24), 0.25),
        ("COTTON", (px + photo_size - 150, py + 120), 0.4),
        ("CASUAL", (px + 18, py + photo_size - 62), 0.55),
        ("70% MATCH", (px + photo_size - 170, py + photo_size - 70), 0.7),
    ]
    for text, (cx, cy), delay in chips:
        ca = fade(t, delay, delay + 0.25)
        if ca <= 0:
            continue
        chip_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        cd = ImageDraw.Draw(chip_layer)
        nudge = int((1 - ca) * 12)
        float_chip(cd, (cx, cy + nudge), text, font(13, "Bold"), fill=(255, 250, 242), ink=INK)
        apply_alpha(chip_layer, ca)
        frame = Image.alpha_composite(frame, chip_layer)
    return frame


def scene_outro(t: float) -> Image.Image:
    frame = background(True)
    e = ease(t)
    tile = LOGO.resize((180, 180), Image.Resampling.LANCZOS)
    frame.alpha_composite(tile, (W // 2 - 90, 250))
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = int(255 * fade(t, 0.1, 0.6))
    tracked(d, "A T E L I E R", (W / 2, 470), font(48, "SemiBold", True), (255, 247, 236, a), 7, "mt")
    tracked(d, "S M A R T   W A R D R O B E", (W / 2, 532), font(13, "Bold"), (255, 247, 236, int(a * 0.65)), 6, "mt")
    d.text((W / 2, 590), "Your wardrobe, curated.", font=font(34, "SemiBold", True), fill=(255, 247, 236, a), anchor="mt")
    d.line((W / 2 - 28, 670, W / 2 + 28, 670), fill=BUTTER + (180,), width=2)
    tracked(d, "FLUTTER  ·  ASP.NET CORE  ·  XIMILAR", (W / 2, 708), font(11, "Bold"), (255, 247, 236, int(a * 0.45)), 4, "mt")
    apply_alpha(layer, a / 255)
    return Image.alpha_composite(frame, layer)


SCENES = [
    (3.8, scene_intro),
    (5.4, scene_login),
    (4.8, scene_wardrobe),
    (5.0, scene_moods),
    (5.2, scene_ai),
    (4.6, scene_outro),
]


def render_frame(t: float) -> Image.Image:
    starts = []
    acc = 0.0
    for dur, fn in SCENES:
        starts.append((acc, acc + dur, fn))
        acc += dur

    idx = 0
    for i, (a, b, _) in enumerate(starts):
        if a <= t < b or i == len(starts) - 1:
            idx = i
            break

    a, b, fn = starts[idx]
    local = (t - a) / (b - a)
    frame = fn(local)

    fade_len = 0.55
    if idx > 0 and t - a < fade_len:
        prev = starts[idx - 1][2](1.0)
        frame = Image.blend(prev, frame, ease((t - a) / fade_len))
    if idx < len(starts) - 1 and b - t < fade_len:
        nxt = starts[idx + 1][2](0.0)
        frame = Image.blend(frame, nxt, ease((b - t) / fade_len))
    return frame.convert("RGB")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    FRAMES.mkdir(parents=True, exist_ok=True)
    total = int(DURATION * FPS)

    for i in range(total):
        t = i / FPS
        render_frame(t).save(FRAMES / f"frame_{i:04d}.png")
        if i % 60 == 0:
            print(f"rendered {i}/{total}", flush=True)

    poster = render_frame(2.1)
    poster.save(OUT_DIR / "atelier-wardrobe-poster.png")

    out = OUT_DIR / "atelier-wardrobe-promo.mp4"
    cmd = [
        "ffmpeg", "-y", "-framerate", str(FPS), "-i", str(FRAMES / "frame_%04d.png"),
        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18",
        "-movflags", "+faststart", str(out),
    ]
    print("encoding…", flush=True)
    subprocess.run(cmd, check=True)
    print(f"wrote {out}", flush=True)


if __name__ == "__main__":
    main()
