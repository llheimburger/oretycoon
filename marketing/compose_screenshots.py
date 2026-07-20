from PIL import Image, ImageDraw, ImageFont, ImageFilter
from iso_cube import render_iso_cube

FONT_BLACK = "/System/Library/Fonts/Supplemental/Arial Black.ttf"
FONT_BOLD = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
EMOJI_FONT = "/System/Library/Fonts/Apple Color Emoji.ttc"

def render_emoji(char, size):
    src = ImageFont.truetype(EMOJI_FONT, 160)
    tmp = Image.new("RGBA", (220, 220), (0, 0, 0, 0))
    d = ImageDraw.Draw(tmp)
    d.text((20, 20), char, font=src, embedded_color=True)
    bbox = tmp.getbbox()
    glyph = tmp.crop(bbox) if bbox else tmp
    return glyph.resize((size, size), Image.LANCZOS)

W, H = 1179, 2556
ASSETS = "/Users/leon/claude/idle game/assets/"

def wrap_text(draw, text, font, max_width):
    words = text.split(" ")
    lines, cur = [], ""
    for w in words:
        trial = (cur + " " + w).strip()
        if draw.textlength(trial, font=font) <= max_width:
            cur = trial
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines

def balanced_wrap(draw, text, font, max_width):
    """Wraps text into the minimum number of lines needed, then chooses the
    split point(s) that minimize the width difference between lines, so a
    headline never ends up as one long line plus one short orphan word."""
    words = text.split(" ")
    n = len(words)
    widths = [draw.textlength(w, font=font) for w in words]
    space_w = draw.textlength(" ", font=font)

    def line_width(i, j):  # words[i:j] inclusive width
        return sum(widths[i:j + 1]) + space_w * (j - i)

    naive = wrap_text(draw, text, font, max_width)
    target_lines = len(naive)
    if target_lines <= 1:
        return naive

    INF = float("inf")
    # dp[i][k] = (max_line_width_so_far, split_points) using words[0:i] into k lines
    dp = [[INF] * (target_lines + 1) for _ in range(n + 1)]
    parent = [[None] * (target_lines + 1) for _ in range(n + 1)]
    dp[0][0] = 0
    for i in range(1, n + 1):
        for k in range(1, target_lines + 1):
            for j in range(k - 1, i):  # line is words[j:i]
                if dp[j][k - 1] == INF:
                    continue
                lw = line_width(j, i - 1)
                if lw > max_width:
                    continue
                cand = max(dp[j][k - 1], lw)
                if cand < dp[i][k]:
                    dp[i][k] = cand
                    parent[i][k] = j
    if dp[n][target_lines] == INF:
        return naive  # fallback, shouldn't happen

    splits = []
    i, k = n, target_lines
    while k > 0:
        j = parent[i][k]
        splits.append((j, i))
        i, k = j, k - 1
    splits.reverse()
    return [" ".join(words[j:i]) for j, i in splits]

def draw_centered_outlined(draw, cx, y, text, font, fill, outline, outline_w=6):
    w = draw.textlength(text, font=font)
    x = cx - w / 2
    for dx in range(-outline_w, outline_w + 1, 2):
        for dy in range(-outline_w, outline_w + 1, 2):
            if dx*dx + dy*dy <= outline_w*outline_w:
                draw.text((x + dx, y + dy), text, font=font, fill=outline)
    draw.text((x, y), text, font=font, fill=fill)
    return w

def make_stat_chip(icon_asset, label, value, accent, width=1000, icon_emoji=None):
    """Custom-drawn (not screenshotted) highlight chip: real small icon,
    label, and a BIG bold value - crisp at any size since it's native text."""
    height = 176
    chip = Image.new("RGBA", (width, height), (20, 27, 34, 235))
    d = ImageDraw.Draw(chip)
    d.rectangle([0, 0, width - 1, height - 1], outline=accent, width=5)

    pad = 28
    icon_size = 92
    if icon_asset:
        icon = Image.open(icon_asset).convert("RGBA").resize((icon_size, icon_size), Image.NEAREST)
        chip.paste(icon, (pad, height // 2 - icon_size // 2), icon)
        text_x = pad + icon_size + 26
    elif icon_emoji:
        icon = render_emoji(icon_emoji, icon_size)
        chip.paste(icon, (pad, height // 2 - icon_size // 2), icon)
        text_x = pad + icon_size + 26

    label_font = ImageFont.truetype(FONT_BOLD, 33)
    value_font = ImageFont.truetype(FONT_BLACK, 58)

    d.text((text_x, pad), label, font=label_font, fill=(190, 200, 208, 255))
    d.text((text_x, height - pad - 58), value, font=value_font, fill=accent)

    return chip

def compose(src, ore_id, out, headline, subtext, cube_y_center, cube_s,
            glow_rgb, chips=None, panel_fade_from=None):
    im = Image.open(src).convert("RGBA")

    patch_w, patch_h = 600, 420
    src_x = W // 2 - patch_w // 2
    clean_patch = im.crop((src_x, 800, src_x + patch_w, 800 + patch_h))
    im.paste(clean_patch, (src_x, 1220))

    if panel_fade_from is not None:
        fade = Image.new("RGBA", (W, H - panel_fade_from), (10, 14, 18, 255))
        im.alpha_composite(fade, (0, panel_fade_from))

    scrim = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scrim)
    band_top, band_bottom = 280, 560
    for yy in range(band_top, band_bottom):
        edge = min(yy - band_top, band_bottom - yy)
        alpha = min(160, edge * 3)
        sd.line([(0, yy), (W, yy)], fill=(0, 0, 0, alpha))
    scrim = scrim.filter(ImageFilter.GaussianBlur(2))
    im = Image.alpha_composite(im, scrim)

    draw = ImageDraw.Draw(im)
    headline_font = ImageFont.truetype(FONT_BLACK, 62)
    sub_font = ImageFont.truetype(FONT_BOLD, 36)

    lines = balanced_wrap(draw, headline.upper(), headline_font, W - 120)
    line_height = 74
    total_h = len(lines) * line_height
    y = band_top + (280 - total_h) / 2 + 10
    for line in lines:
        draw_centered_outlined(draw, W / 2, y, line, headline_font, (255, 210, 90, 255), (10, 10, 14, 255), outline_w=7)
        y += line_height
    y += 10
    sub_lines = balanced_wrap(draw, subtext, sub_font, W - 160)
    for line in sub_lines:
        draw_centered_outlined(draw, W / 2, y, line, sub_font, (235, 235, 235, 255), (10, 10, 14, 255), outline_w=5)
        y += 46

    cube = render_iso_cube(f"{ASSETS}ore-{ore_id}.png", s=cube_s, height_ratio=1.0)
    cw, ch = cube.size

    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_shape = Image.new("L", (W, H), 0)
    gd = ImageDraw.Draw(glow_shape)
    gx, gy = W // 2, cube_y_center
    gr = int(cube_s * 0.95)
    gd.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=110)
    glow_shape = glow_shape.filter(ImageFilter.GaussianBlur(40))
    glow_color = Image.new("RGBA", (W, H), glow_rgb)
    glow = Image.composite(glow_color, glow, glow_shape)
    im = Image.alpha_composite(im, glow)

    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow_alpha = cube.split()[3].point(lambda a: 170 if a > 0 else 0)
    shadow_layer = Image.new("RGBA", cube.size, (0, 0, 0, 255))
    shadow_layer.putalpha(shadow_alpha)
    paste_x = W // 2 - cw // 2
    paste_y = cube_y_center - ch // 2
    shadow.paste(shadow_layer, (paste_x + 14, paste_y + 60), shadow_layer)
    shadow = shadow.filter(ImageFilter.GaussianBlur(14))
    im = Image.alpha_composite(im, shadow)

    im.paste(cube, (paste_x, paste_y), cube)

    if chips:
        chip_w = 980
        chip_gap = 30
        chip_h = 176
        cube_bottom = paste_y + ch
        n = len(chips)
        block_h = n * chip_h + (n - 1) * chip_gap
        avail_top, avail_bottom = cube_bottom + 40, H - 90
        y = avail_top + max(0, (avail_bottom - avail_top - block_h)) // 2
        for icon_asset, icon_emoji, label, value, accent in chips:
            chip = make_stat_chip(icon_asset, label, value, accent, width=chip_w, icon_emoji=icon_emoji)
            cx = W // 2 - chip_w // 2
            cshadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            cshadow_layer = Image.new("RGBA", chip.size, (0, 0, 0, 130))
            cshadow.paste(cshadow_layer, (cx + 8, y + 10))
            cshadow = cshadow.filter(ImageFilter.GaussianBlur(14))
            im = Image.alpha_composite(im, cshadow)
            im.paste(chip, (cx, y), chip)
            y += chip_h + chip_gap

    im.convert("RGB").save(out)
    print("saved", out)

# Diamant-Akzent (cyan) fürs Hero-Bild
compose(
    "shot1_hero.png", "diamond", "v5_1_hero.png",
    "Grabe dich durch 25 einzigartige Minen",
    "Von Erde bis Urmetall – jede Mine mit eigenem Look",
    cube_y_center=1420, cube_s=420,
    glow_rgb=(90, 220, 225, 255),
)

# Smaragd-Akzent (grün) fürs Shop-Bild
compose(
    "shot2_shop.png", "emerald", "v5_2_shop.png",
    "Rüste deine Förderung auf",
    "Kaufe ×1, ×10, ×100 oder direkt Max",
    cube_y_center=1000, cube_s=300,
    glow_rgb=(60, 210, 130, 255),
    panel_fade_from=1950,
    chips=[
        (ASSETS + "gen-emerald-1.png", None, "HANDELS-POSTEN", "×7 auf einen Klick", (80, 220, 140, 255)),
        (ASSETS + "gen-emerald-2.png", None, "SMARAGD-SCHNITTMASCHINE", "×12 auf einen Klick", (80, 220, 140, 255)),
    ],
)

# Netherite-Akzent fürs Rebirth-Bild (thematisch der Rebirth-Trigger)
compose(
    "shot3_rebirth.png", "netherite", "v5_3_rebirth.png",
    "Werde wiedergeboren und wachse weiter",
    "Sammle Kerne für dauerhafte Boosts",
    cube_y_center=1000, cube_s=300,
    glow_rgb=(200, 160, 110, 255),
    panel_fade_from=1950,
    chips=[
        (None, "♻️", "REBIRTHS INSGESAMT", "3× wiedergeboren", (210, 175, 140, 255)),
        (None, "💠", "KERNE GESAMMELT", "156 Kerne", (210, 175, 140, 255)),
    ],
)

# Amethyst-Akzent (violett) fürs Statistik-Bild
compose(
    "shot4_stats.png", "amethyst", "v5_4_stats.png",
    "Verfolge jeden Fortschritt",
    "Klicks, Diamanten, Rebirths – alles im Blick",
    cube_y_center=1000, cube_s=300,
    glow_rgb=(160, 100, 230, 255),
    panel_fade_from=1950,
    chips=[
        (None, "⛏️", "INSGESAMT GEFÖRDERT", "8.40 Mrd. kg", (185, 130, 235, 255)),
        (None, "💎", "DIAMANTEN GEFUNDEN", "217 Stück", (185, 130, 235, 255)),
    ],
)
