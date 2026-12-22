#!/usr/bin/env python3
# Génère les polices bitmap de l'appli Cocktails (Lutro, format « image font » de LÖVE).
# Lutro compare des OCTETS : jeu latin-1 (0x20-0x7E, 0xA0-0xFF) + œ Œ € ’ … – — placés en 0x80-0x86.
# main.lua convertit l'UTF-8 vers ces octets (fonction enc). Usage : scripts/bar-fonts.py storage/roms/bar/fonts
import sys, os
from PIL import Image, ImageDraw, ImageFont
OUT = sys.argv[1]
NOTO = '/usr/share/fonts/truetype/noto/'
FACES = {'r': NOTO + 'NotoSans-Regular.ttf', 'b': NOTO + 'NotoSans-Bold.ttf'}
COLORS = {'white': 'f4f1ea', 'gold': 'f2c14e', 'grey': '8f97ab', 'dark': '1b1f2e', 'green': '7ed491', 'red': 'ef7a6b'}
SETS = [('b', 28, ['white', 'gold']), ('b', 20, ['white', 'gold', 'dark', 'green']),
        ('r', 20, ['white', 'grey', 'dark', 'green', 'red']), ('r', 16, ['white', 'grey', 'gold', 'dark'])]
SPECIAL = ['œ', 'Œ', '€', '’', '…', '–', '—']
chars = [chr(c) for c in range(32, 127)] + SPECIAL + [chr(c) for c in range(0xA1, 0x100) if c != 0xAD]
codes = bytes(range(32, 127)) + bytes(range(0x80, 0x80 + len(SPECIAL))) + bytes(c for c in range(0xA1, 0x100) if c != 0xAD)
assert len(chars) == len(codes) < 256
os.makedirs(OUT, exist_ok=True)
open(os.path.join(OUT, 'chars.bin'), 'wb').write(codes)
for face, size, cols in SETS:
    f = ImageFont.truetype(FACES[face], size)
    asc, desc = f.getmetrics(); h = asc + desc
    glyphs = []
    for c in chars:
        w = max(1, int(round(f.getlength(c))))
        g = Image.new('L', (w + 8, h), 0)          # marge : rien ne déborde sur le voisin
        ImageDraw.Draw(g).text((4, 0), c, font=f, fill=255)
        glyphs.append((g.crop((4, 0, 4 + w, h)), w))
    W = 1 + sum(w + 1 for _, w in glyphs)
    for col in cols:
        rgb = tuple(int(COLORS[col][i:i + 2], 16) for i in (0, 2, 4))
        im = Image.new('RGBA', (W, h), (0, 0, 0, 0)); px = im.load(); x = 0
        for g, w in glyphs:
            for y in range(h): px[x, y] = (255, 0, 255, 255)
            gp = g.load()
            for gx in range(w):
                for y in range(h):
                    if gp[gx, y] >= 100: px[x + 1 + gx, y] = rgb + (255,)
            x += w + 1
        for y in range(h): px[x, y] = (255, 0, 255, 255)
        im.save(os.path.join(OUT, '%s%d_%s.png' % (face, size, col)), optimize=True)
print(len(chars), 'caractères')
