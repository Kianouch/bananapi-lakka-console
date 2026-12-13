#!/usr/bin/env python3
"""Build the "flatux" menu look from a retroarch-assets checkout or zip (1.22.0 tested).
Usage: python3 scripts/make-look-flatux.py /path/to/retroarch-assets
  - storage/assets/xmb/custom/ = the flatux icon set (Lakka overlays /storage/assets on its assets, and
    xmb_theme "7" = Custom loads assets/xmb/custom), + 2 icons RetroArch 1.9.14 still uses, from monochrome;
  - storage/wallpapers/posterized/<playlist>.png = per-console wallpapers ("posterized consoles"), cropped to
    1280x720 (720p output, less to decode on the Mali-400); systems without one get the closest picture.
Then: ./release.sh, and on the console theme.sh flatux (storage/themes/flatux.cfg)."""
import os
import shutil
import sys
from PIL import Image

A = sys.argv[1]
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 1280, 720
SYSTEMS = ["Nintendo - Super Nintendo Entertainment System", "Nintendo - Nintendo Entertainment System",
           "Sega - Mega Drive - Genesis", "Sega - Master System - Mark III", "Nintendo - Game Boy",
           "Nintendo - Game Boy Color", "Nintendo - Game Boy Advance", "Sony - PlayStation",
           "FBNeo - Arcade Games", "Mattel - Intellivision", "DOOM"]
CLOSEST = {"FBNeo - Arcade Games": "MAME", "Nintendo - Game Boy Advance": "Nintendo - Game Boy Color",
           "DOOM": "DOS"}

dst = os.path.join(BASE, "storage/assets/xmb/custom")
shutil.rmtree(dst, ignore_errors=True)
shutil.copytree(os.path.join(A, "xmb/flatux/png"), os.path.join(dst, "png"))
shutil.copy(os.path.join(A, "xmb/flatux/font.ttf"), dst)
for f in ("disc.png", "on_alt.png"):
    t = os.path.join(dst, "png", f)
    if not os.path.exists(t):
        shutil.copy(os.path.join(A, "xmb/monochrome/png", f), t)


def cover(p):
    im = Image.open(p).convert("RGB")
    r = max(W / im.width, H / im.height)
    im = im.resize((round(im.width * r), round(im.height * r)), Image.LANCZOS)
    x, y = (im.width - W) // 2, (im.height - H) // 2
    return im.crop((x, y, x + W, y + H))


src = os.path.join(A, "wallpapers/posterized consoles/1440x900")
out = os.path.join(BASE, "storage/wallpapers/posterized")
os.makedirs(out, exist_ok=True)
cover(os.path.join(src, "MENU .png")).save(os.path.join(out, "menu.png"), optimize=True)
for s in SYSTEMS:
    p = os.path.join(src, CLOSEST.get(s, s) + ".png")
    if not os.path.exists(p):
        p = os.path.join(src, "MENU .png")
    cover(p).save(os.path.join(out, s + ".png"), optimize=True)
print("icons:", dst, "| wallpapers:", out)
