#!/usr/bin/env python3
"""Simulated XMB previews (NOT screenshots): wallpaper + console icon row + game list. Writes PNGs into OUTDIR.
Usage: preview-looks.py ASSETS_1_22 IMAGE_ASSETS STORAGE OUTDIR"""
import json
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

A, IMGA, ST, OUT = sys.argv[1:5]
W, H = 1280, 720
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONTB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
SYSTEMS = ["Nintendo - Super Nintendo Entertainment System", "Nintendo - Nintendo Entertainment System",
           "Sega - Mega Drive - Genesis", "Sega - Master System - Mark III", "Nintendo - Game Boy",
           "Nintendo - Game Boy Color", "Nintendo - Game Boy Advance", "Sony - PlayStation",
           "FBNeo - Arcade Games", "Mattel - Intellivision", "DOOM"]
SEL = 0
SNES = SYSTEMS[0]

LOOKS = [
    ("1", "flatux + fond « posterized consoles »", "Propre et coloré",
     os.path.join(A, "xmb/flatux/png"), os.path.join(A, "wallpapers/posterized consoles/1440x900", SNES + ".png")),
    ("2", "daite + dégradé nouvel an", "Sobre, pour la soirée",
     os.path.join(A, "xmb/daite/png"), os.path.join(ST, "wallpapers/nouvel-an.png")),
    ("3", "flatux + fond « blurred-consoles »", "Un fond par console (ici SNES)",
     os.path.join(A, "xmb/flatux/png"), os.path.join(A, "wallpapers/blurred-consoles", SNES + ".png")),
    ("4", "retrosystem + notre fond CRT", "Fait vintage",
     os.path.join(IMGA, "xmb/retrosystem/png"), os.path.join(ST, "wallpapers/crt.png")),
]


def font(size, bold=False):
    return ImageFont.truetype(FONTB if bold else FONT, size)


def cover(path):
    im = Image.open(path).convert("RGB")
    r = max(W / im.width, H / im.height)
    im = im.resize((int(im.width * r + 0.5), int(im.height * r + 0.5)), Image.LANCZOS)
    x, y = (im.width - W) // 2, (im.height - H) // 2
    return im.crop((x, y, x + W, y + H))


def icon(d, name, size, alpha=255):
    p = os.path.join(d, name + ".png")
    if not os.path.exists(p):
        return None
    im = Image.open(p).convert("RGBA").resize((size, size), Image.LANCZOS)
    if alpha < 255:
        a = im.getchannel("A").point(lambda v: v * alpha // 255)
        im.putalpha(a)
    return im


def games(system, n=6):
    p = os.path.join(ST, "playlists", system + ".lpl")
    try:
        return [i["label"] for i in json.load(open(p))["items"]][:n]
    except Exception:
        return []


def render(look):
    num, title, mood, icons, wall = look
    im = cover(wall).convert("RGBA")
    d = ImageDraw.Draw(im)
    # header, like XMB: title left, (hidden clock)
    d.text((60, 30), "Super Nintendo Entertainment System", font=font(26), fill=(255, 255, 255, 235))
    # icon row: selected icon big at x=200, others to the right
    x = 140
    for i, s in enumerate(SYSTEMS):
        big = i == SEL
        size = 150 if big else 84
        ic = icon(icons, s, size, 255 if big else 170)
        if ic:
            y = 110 if big else 143
            im.alpha_composite(ic, (x, y))
        x += (size + 60) if big else 104
    # game list under the selected icon
    content = icon(icons, SNES + "-content", 56) or icon(icons, SNES, 56, 220)
    y = 300
    for j, g in enumerate(games(SNES)):
        a = 255 if j == 0 else 170
        if content:
            c = content.copy()
            c.putalpha(c.getchannel("A").point(lambda v, a=a: v * a // 255))
            im.alpha_composite(c, (215, y - 10))
        d.text((300, y), g, font=font(30 if j == 0 else 24, j == 0), fill=(255, 255, 255, a))
        y += 62 if j == 0 else 50
    # caption band
    band = Image.new("RGBA", (W, 64), (0, 0, 0, 165))
    im.alpha_composite(band, (0, H - 64))
    d = ImageDraw.Draw(im)
    d.text((24, H - 50), "Look %s : %s — %s" % (num, title, mood), font=font(24, True), fill=(255, 255, 255))
    d.text((W - 300, H - 44), "simulation, pas une capture", font=font(18), fill=(255, 210, 120))
    return im.convert("RGB")


os.makedirs(OUT, exist_ok=True)
shots = []
for lk in LOOKS:
    im = render(lk)
    fn = os.path.join(OUT, "look-%s.png" % lk[0])
    im.save(fn, optimize=True)
    shots.append(im)
    print(fn)
grid = Image.new("RGB", (W, H), (20, 20, 20))
for i, im in enumerate(shots):
    grid.paste(im.resize((W // 2 - 6, H // 2 - 6), Image.LANCZOS), ((i % 2) * (W // 2) + 3, (i // 2) * (H // 2) + 3))
fn = os.path.join(OUT, "looks-recap.png")
grid.save(fn, optimize=True)
print(fn)
