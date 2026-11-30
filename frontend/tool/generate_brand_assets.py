#!/usr/bin/env python3
"""Generate the Atelier Wardrobe mark and macOS app icons.

The app draws the same mark in Flutter (`lib/core/ui/brand.dart`) so the in-app
logo can follow the active theme. This script produces the static macOS icon and
the source PNG used in docs.

    python3 frontend/tool/generate_brand_assets.py
"""

from __future__ import annotations

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
FRONTEND = ROOT / "frontend"
BRAND_DIR = FRONTEND / "assets" / "brand"
ICONSET = FRONTEND / "macos" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"

MASTER = 2048
SCALE = MASTER / 1024.0

CREAM = (255, 247, 236, 255)
BUTTER = (255, 209, 102, 255)
BACKGROUND_TOP = np.array([33, 28, 23], dtype=np.float32)
BACKGROUND_BOTTOM = np.array([20, 17, 14], dtype=np.float32)


def p(x: float, y: float) -> tuple[float, float]:
    return x * 1024 * SCALE, y * 1024 * SCALE


def cubic(p0, p1, p2, p3, steps: int = 64):
    points = []
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        x = u**3 * p0[0] + 3 * u**2 * t * p1[0] + 3 * u * t**2 * p2[0] + t**3 * p3[0]
        y = u**3 * p0[1] + 3 * u**2 * t * p1[1] + 3 * u * t**2 * p2[1] + t**3 * p3[1]
        points.append((x, y))
    return points


def squircle_mask(size: int, exponent: float = 4.2) -> Image.Image:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    cx = cy = (size - 1) / 2
    radius = size * 0.5
    nx = np.abs((xx - cx) / radius)
    ny = np.abs((yy - cy) / radius)
    inside = (nx**exponent + ny**exponent) <= 1.0
    mask = (inside * 255).astype(np.uint8)
    return Image.fromarray(mask).filter(ImageFilter.GaussianBlur(size * 0.003))


def gradient_background(size: int) -> Image.Image:
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    t = np.clip((xx / size) * 0.45 + (yy / size) * 0.55, 0, 1)[..., None]
    rgb = BACKGROUND_TOP * (1 - t) + BACKGROUND_BOTTOM * t

    # Gentle warm light from the top left.
    dist = np.sqrt(((xx - size * 0.2) / (size * 0.85)) ** 2 + ((yy - size * 0.12) / (size * 0.85)) ** 2)
    glow = np.clip(1 - dist, 0, 1)[..., None] ** 2
    rgb = rgb + glow * np.array([22, 16, 11], dtype=np.float32)
    rgb = np.clip(rgb, 0, 255).astype(np.uint8)
    return Image.fromarray(rgb).convert("RGBA")


def draw_round_line(draw: ImageDraw.ImageDraw, points, width: int, fill):
    draw.line(points, fill=fill, width=width, joint="curve")
    radius = width / 2
    for x, y in (points[0], points[-1]):
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=fill)


def sparkle(draw: ImageDraw.ImageDraw, cx: float, cy: float, radius: float, fill, waist: float = 0.25):
    points = []
    for i in range(8):
        angle = (math.pi / 4) * i - math.pi / 2
        r = radius if i % 2 == 0 else radius * waist
        points.append((cx + math.cos(angle) * r, cy + math.sin(angle) * r))
    draw.polygon(points, fill=fill)


def make_master() -> Image.Image:
    size = MASTER
    background = gradient_background(size)
    mask = squircle_mask(size)

    icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    icon.paste(background, (0, 0), mask)

    border = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(border)
    inset = int(size * 0.018)
    bdraw.rounded_rectangle(
        (inset, inset, size - inset, size - inset),
        radius=int(size * 0.225),
        outline=(255, 247, 236, 24),
        width=max(2, int(size * 0.004)),
    )
    icon = Image.alpha_composite(icon, border)

    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    stroke = max(6, int(36 * SCALE))

    # The hanger that doubles as an "A".
    draw_round_line(draw, [p(0.28, 0.72), p(0.50, 0.33), p(0.72, 0.72)], stroke, CREAM)
    draw_round_line(draw, [p(0.375, 0.575), p(0.625, 0.575)], stroke, CREAM)

    hook = [p(0.50, 0.33), p(0.50, 0.265)]
    hook += cubic(p(0.50, 0.265), p(0.50, 0.225), p(0.548, 0.205), p(0.578, 0.228))
    hook += cubic(p(0.578, 0.228), p(0.608, 0.252), p(0.585, 0.286), p(0.555, 0.286))
    draw_round_line(draw, hook, stroke, CREAM)

    sparkle(draw, *p(0.785, 0.235), 62 * SCALE, BUTTER)
    draw.ellipse((*p(0.835, 0.295), *p(0.853, 0.313)), fill=(255, 209, 102, 190))
    return Image.alpha_composite(icon, layer)


def main() -> None:
    BRAND_DIR.mkdir(parents=True, exist_ok=True)
    ICONSET.mkdir(parents=True, exist_ok=True)

    master = make_master()
    master.resize((1024, 1024), Image.LANCZOS).save(BRAND_DIR / "logo_mark_1024.png", optimize=True)
    master.resize((512, 512), Image.LANCZOS).save(BRAND_DIR / "logo_mark.png", optimize=True)
    master.resize((256, 256), Image.LANCZOS).save(BRAND_DIR / "logo_mark_256.png", optimize=True)

    for size in (16, 32, 64, 128, 256, 512, 1024):
        master.resize((size, size), Image.LANCZOS).save(
            ICONSET / f"app_icon_{size}.png", optimize=True
        )

    print(f"Wrote brand assets to {BRAND_DIR}")
    print(f"Wrote macOS icons to {ICONSET}")


if __name__ == "__main__":
    main()
