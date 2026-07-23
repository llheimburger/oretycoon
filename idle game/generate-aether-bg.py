#!/usr/bin/env python3
# Generates a standalone background scene for the Aether panel: bright blue
# sky, a few fluffy clouds, green meadow - a deliberate visual break from the
# dark mine-themed modal chrome used everywhere else, matching the "helle
# Gegenwelt" concept from the original Aether design.
#
# Flat-shape pixel-art style (hard edges, no anti-aliasing), same visual
# language as the rest of the game's assets, just at a larger canvas since
# this is a background, not a small icon.

from PIL import Image, ImageDraw
import os

W, H = 480, 300
ASSETS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets")


def C(hex_str, alpha=255):
    hex_str = hex_str.lstrip("#")
    r = int(hex_str[0:2], 16)
    g = int(hex_str[2:4], 16)
    b = int(hex_str[4:6], 16)
    return (r, g, b, alpha)


def draw_cloud(d, cx, cy, scale=1.0):
    puffs = [
        (0, 0, 26), (-20, 6, 18), (20, 6, 18),
        (-34, 12, 12), (34, 12, 12), (-8, -8, 16), (10, -8, 15),
    ]
    for dx, dy, r in puffs:
        r = r * scale
        x = cx + dx * scale
        y = cy + dy * scale
        d.ellipse([x - r, y - r * 0.75, x + r, y + r * 0.75], fill=C("ffffff"))
    # soft shadow underside
    for dx, dy, r in puffs:
        r = r * scale
        x = cx + dx * scale
        y = cy + dy * scale + r * 0.35
        d.ellipse([x - r * 0.9, y - r * 0.4, x + r * 0.9, y + r * 0.4], fill=C("dff2fb"))


def build():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    d = ImageDraw.Draw(img)

    horizon = int(H * 0.62)

    # sky: banded gradient (flat steps, matches the hard-edged style rather
    # than a smooth PIL gradient)
    sky_bands = ["4fa8e6", "5cb3ec", "6ebdf0", "82c8f4", "9ad4f7", "b6e2fa"]
    band_h = horizon / len(sky_bands)
    for i, hexcol in enumerate(sky_bands):
        y0 = int(i * band_h)
        y1 = int((i + 1) * band_h) + 1
        d.rectangle([0, y0, W, y1], fill=C(hexcol))

    # sun glow, upper right
    d.ellipse([W - 110, -40, W + 10, 60], fill=C("fff6c8"))
    d.ellipse([W - 90, -20, W - 10, 40], fill=C("fffbe6"))

    # clouds
    draw_cloud(d, 90, 70, 1.15)
    draw_cloud(d, 260, 45, 0.85)
    draw_cloud(d, 380, 110, 1.0)

    # meadow: banded green, darker toward the front for depth
    meadow_bands = ["9fdb6e", "8fd15c", "7cc94a", "68bf3a"]
    band_h = (H - horizon) / len(meadow_bands)
    for i, hexcol in enumerate(meadow_bands):
        y0 = horizon + int(i * band_h)
        y1 = horizon + int((i + 1) * band_h) + 1
        d.rectangle([0, y0, W, y1], fill=C(hexcol))

    # wavy horizon line for a hand-drawn feel instead of a hard rectangle edge
    import math
    pts = []
    for x in range(0, W + 8, 8):
        y = horizon + int(4 * math.sin(x / 38.0))
        pts.append((x, y))
    d.polygon(pts + [(W, horizon - 6), (0, horizon - 6)], fill=C(sky_bands[-1]))
    d.polygon(pts + [(W, horizon + 40), (0, horizon + 40)], fill=C(meadow_bands[0]))

    # small grass tufts scattered along the front band
    import random
    random.seed(7)
    for _ in range(60):
        x = random.randint(0, W)
        y = random.randint(H - 26, H - 4)
        h = random.randint(5, 10)
        d.line([x, y, x - 2, y - h], fill=C("558c2b"), width=2)
        d.line([x, y, x + 2, y - h], fill=C("558c2b"), width=2)
        d.line([x, y, x, y - h - 2], fill=C("6ea63a"), width=2)

    img.save(os.path.join(ASSETS_DIR, "aether-scene-bg.png"))


if __name__ == "__main__":
    build()
    print("Done.")
