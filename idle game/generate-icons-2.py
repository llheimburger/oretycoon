#!/usr/bin/env python3
# Python sibling of generate-pixel-icons.ps1 (pwsh isn't available on this machine).
# Mirrors that script's conventions exactly: 16x16 canvas, transparent background,
# hard pixel edges (no anti-aliasing), simple flat 2-tone shapes built from
# polygons/ellipses/lines with explicit pixel coordinates.
#
# Generates the UI icon set that replaces the game's remaining native emoji
# (menu tiles, HUD badges, toasts, settings, achievements, locks, etc.) with
# pixel art in the same visual language as the existing ore/generator/aether assets.

from PIL import Image, ImageDraw
import os

SIZE = 16
ASSETS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets")


def new_icon(name, draw_fn):
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    draw_fn(d)
    img.save(os.path.join(ASSETS_DIR, name))


def C(hex_str, alpha=255):
    hex_str = hex_str.lstrip("#")
    r = int(hex_str[0:2], 16)
    g = int(hex_str[2:4], 16)
    b = int(hex_str[4:6], 16)
    return (r, g, b, alpha)


# ---------- Draw functions (one per icon, 16x16 canvas) ----------

def draw_diamond(d):
    # Deliberately white/silver-dominant with a cyan facet accent, distinct from
    # icon-multiplier.png (flat pale sky-blue gem, same silhouette family).
    d.polygon([(8, 1), (14, 6), (8, 15), (2, 6)], fill=C("f5f9fa"))
    d.polygon([(8, 1), (14, 6), (8, 8), (2, 6)], fill=C("00c9d4"))
    d.polygon([(8, 1), (11, 6), (8, 6), (5, 6)], fill=C("ffffff"))


def draw_core(d):
    d.polygon([(8, 1), (12, 6), (8, 15), (4, 6)], fill=C("b060e0"))
    d.polygon([(8, 1), (10, 6), (8, 9), (6, 6)], fill=C("e8b8ff"))


def draw_star(d):
    pts = [(8, 1), (10, 6), (15, 6), (11, 9), (12, 14), (8, 11), (4, 14), (5, 9), (1, 6), (6, 6)]
    d.polygon(pts, fill=C("f1c40f"))
    d.polygon([(8, 1), (9, 5), (8, 6), (7, 5)], fill=C("fff2b0"))


def draw_recycle(d):
    d.arc([1, 1, 14, 14], start=20, end=300, fill=C("2ecc71"), width=2)
    d.polygon([(11, 1), (15, 3), (11, 6)], fill=C("2ecc71"))


def draw_sparkle(d):
    d.polygon([(8, 1), (9, 8), (8, 15), (7, 8)], fill=C("fff2b0"))
    d.polygon([(1, 8), (8, 7), (15, 8), (8, 9)], fill=C("fff2b0"))
    d.polygon([(12, 1), (13, 3), (15, 4), (13, 5), (12, 7), (11, 5), (9, 4), (11, 3)], fill=C("bfe8ff"))


def draw_trophy(d):
    d.polygon([(4, 2), (12, 2), (10, 8), (6, 8)], fill=C("f1c40f"))
    d.rectangle([4, 2, 12, 3], fill=C("fff2b0"))
    d.arc([0, 2, 5, 7], start=90, end=270, fill=C("f1c40f"), width=2)
    d.arc([11, 2, 16, 7], start=270, end=90, fill=C("f1c40f"), width=2)
    d.rectangle([7, 8, 9, 11], fill=C("f1c40f"))
    d.rectangle([5, 12, 11, 14], fill=C("f1c40f"))


def draw_chart(d):
    d.rectangle([2, 10, 5, 14], fill=C("5c85ff"))
    d.rectangle([7, 6, 10, 14], fill=C("5c85ff"))
    d.rectangle([12, 2, 15, 14], fill=C("9fc3ff"))


def draw_lock(d):
    d.arc([4, 1, 12, 9], start=180, end=360, fill=C("a0a0a0"), width=2)
    d.rectangle([3, 7, 13, 15], fill=C("4a4a4a"))
    d.rectangle([7, 9, 9, 11], fill=C("2a2a2a"))
    d.rectangle([7.5, 11, 8.5, 13], fill=C("2a2a2a"))


def draw_unlock(d):
    d.arc([2, 0, 10, 8], start=200, end=360, fill=C("a0a0a0"), width=2)
    d.rectangle([3, 7, 13, 15], fill=C("4a4a4a"))
    d.rectangle([3, 7, 13, 8], fill=C("f1c40f"))
    d.rectangle([7, 9, 9, 11], fill=C("2a2a2a"))
    d.rectangle([7.5, 11, 8.5, 13], fill=C("2a2a2a"))


def draw_lightning(d):
    d.polygon([(9, 1), (4, 9), (7, 9), (6, 14), (13, 6), (9, 6)], fill=C("ffe066"))
    d.polygon([(9, 1), (6, 8), (7, 8), (9, 6)], fill=C("fff8d8"))


def draw_confetti(d):
    d.rectangle([2, 2, 4, 4], fill=C("ffd23f"))
    d.rectangle([11, 1, 13, 3], fill=C("e03c3c"))
    d.rectangle([12, 9, 14, 11], fill=C("2ecc71"))
    d.rectangle([2, 11, 4, 13], fill=C("5c85ff"))
    d.rectangle([7, 6, 9, 8], fill=C("ffd23f"))
    d.line([6, 3, 8, 5], fill=C("e03c3c"), width=1)
    d.line([11, 6, 13, 8], fill=C("2ecc71"), width=1)


def draw_check(d):
    d.ellipse([1, 1, 15, 15], fill=C("2ecc71"))
    d.line([4, 8, 7, 11], fill=C("f5f5f5"), width=2)
    d.line([7, 11, 12, 4], fill=C("f5f5f5"), width=2)


def draw_gear(d):
    d.ellipse([3, 3, 13, 13], fill=C("a0a0a0"))
    for (x1, y1, x2, y2) in [(7, 0, 9, 3), (7, 13, 9, 16), (0, 7, 3, 9), (13, 7, 16, 9),
                              (1.5, 1.5, 4, 4), (12, 1.5, 14.5, 4), (1.5, 12, 4, 14.5), (12, 12, 14.5, 14.5)]:
        d.rectangle([x1, y1, x2, y2], fill=C("a0a0a0"))
    d.ellipse([6, 6, 10, 10], fill=C("5a5a5a"))


def draw_speaker(d):
    d.rectangle([2, 6, 5, 10], fill=C("7a828c"))
    d.polygon([(5, 6), (9, 2), (9, 14), (5, 10)], fill=C("7a828c"))
    d.arc([9, 3, 14, 13], start=290, end=70, fill=C("5c85ff"), width=1)
    d.arc([9, 5, 12, 11], start=290, end=70, fill=C("5c85ff"), width=1)


def draw_haptic(d):
    d.rectangle([5, 2, 11, 14], fill=C("7a828c"))
    d.rectangle([6, 3, 10, 12], fill=C("c8d0d8"))
    d.line([2, 5, 2, 11], fill=C("a0a8b0"), width=1)
    d.line([0, 6, 0, 10], fill=C("a0a8b0"), width=1)
    d.line([14, 5, 14, 11], fill=C("a0a8b0"), width=1)
    d.line([16, 6, 16, 10], fill=C("a0a8b0"), width=1)


def draw_globe(d):
    d.ellipse([1, 1, 15, 15], fill=C("5c85ff"))
    d.line([8, 1, 8, 15], fill=C("2d5be0"), width=1)
    d.arc([3, 1, 13, 15], start=0, end=360, fill=C("2d5be0"), width=1)
    d.line([1, 6, 15, 6], fill=C("2d5be0"), width=1)
    d.line([1, 10, 15, 10], fill=C("2d5be0"), width=1)
    d.polygon([(4, 4), (6, 4), (6, 6), (4, 7)], fill=C("2ecc71"))
    d.polygon([(9, 10), (12, 9), (13, 12), (10, 13)], fill=C("2ecc71"))


def draw_rock(d):
    d.polygon([(2, 9), (5, 4), (10, 3), (14, 7), (13, 12), (8, 14), (3, 13)], fill=C("8a8a90"))
    d.polygon([(5, 4), (10, 3), (9, 7), (5, 7)], fill=C("a8a8a8"))
    d.polygon([(3, 13), (8, 14), (8, 10), (4, 10)], fill=C("6a6a70"))


def draw_tap(d):
    d.arc([1, 6, 15, 16], start=180, end=360, fill=C("bfe8ff"), width=1)
    d.arc([4, 8, 12, 16], start=180, end=360, fill=C("bfe8ff"), width=1)
    d.rounded_rectangle([6, 1, 10, 10], radius=2, fill=C("d9a066"))
    d.ellipse([6, 8, 10, 12], fill=C("d9a066"))


def draw_stopwatch(d):
    d.rectangle([6, 0, 10, 1], fill=C("5a5a5a"))
    d.ellipse([2, 3, 14, 15], fill=C("c8d0d8"))
    d.ellipse([3, 4, 13, 14], fill=C("f5f5f5"))
    d.line([8, 9, 8, 5], fill=C("3a3a3a"), width=1)
    d.line([8, 9, 11, 9], fill=C("3a3a3a"), width=1)
    d.ellipse([7, 8, 9, 10], fill=C("3a3a3a"))


def draw_sprout(d):
    d.rectangle([2, 13, 14, 15], fill=C("8b5a2b"))
    d.line([8, 13, 8, 7], fill=C("2ecc71"), width=1)
    d.polygon([(8, 8), (3, 5), (5, 10), (8, 9)], fill=C("2ecc71"))
    d.polygon([(8, 6), (13, 4), (11, 9), (8, 8)], fill=C("58e08f"))


def draw_info(d):
    d.ellipse([1, 1, 15, 15], fill=C("5c85ff"))
    d.rectangle([7, 4, 9, 6], fill=C("f5f5f5"))
    d.rectangle([7, 7, 9, 12], fill=C("f5f5f5"))


ICONS = {
    "icon-diamond.png": draw_diamond,
    "icon-core.png": draw_core,
    "icon-star.png": draw_star,
    "icon-recycle.png": draw_recycle,
    "icon-sparkle.png": draw_sparkle,
    "icon-trophy.png": draw_trophy,
    "icon-chart.png": draw_chart,
    "icon-lock.png": draw_lock,
    "icon-unlock.png": draw_unlock,
    "icon-lightning.png": draw_lightning,
    "icon-confetti.png": draw_confetti,
    "icon-check.png": draw_check,
    "icon-gear.png": draw_gear,
    "icon-speaker.png": draw_speaker,
    "icon-haptic.png": draw_haptic,
    "icon-globe.png": draw_globe,
    "icon-rock.png": draw_rock,
    "icon-tap.png": draw_tap,
    "icon-stopwatch.png": draw_stopwatch,
    "icon-sprout.png": draw_sprout,
    "icon-info.png": draw_info,
}

if __name__ == "__main__":
    for name, fn in ICONS.items():
        new_icon(name, fn)
    print("Done. Generated", len(ICONS), "icons in", ASSETS_DIR)
