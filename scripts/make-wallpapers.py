#!/usr/bin/env python3
"""Generate the 10 menu wallpapers (1280x720) with ImageMagick. Usage: make-wallpapers.py [out_dir]"""
import random, subprocess, os
import sys
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "storage", "wallpapers"); os.makedirs(OUT, exist_ok=True)
W, H = 1280, 720
F = "/usr/share/fonts/truetype/noto/"
def run(args): subprocess.run(["convert"] + args, check=True)
def dots(seed, n, colors, rmax, region=(0, 0, W, H), avoid=None):
    r = random.Random(seed); cmds = []
    for _ in range(n):
        x = r.randint(region[0], region[2]); y = r.randint(region[1], region[3])
        if avoid and avoid[0] < x < avoid[2] and avoid[1] < y < avoid[3] and r.random() < .75: continue
        rad = r.uniform(.6, rmax); c = r.choice(colors)
        cmds += ["-fill", c, "-draw", f"circle {x},{y} {x+rad:.1f},{y}"]
    return cmds
def flakes(seed, n, color, smax):
    r = random.Random(seed); cmds = ["-stroke", color, "-strokewidth", "1.4", "-fill", "none"]
    for _ in range(n):
        x, y, s = r.randint(0, W), r.randint(0, H), r.uniform(4, smax)
        for a in ((s, 0), (s*.5, s*.866), (s*.5, -s*.866)):
            cmds += ["-draw", f"line {x-a[0]:.1f},{y-a[1]:.1f} {x+a[0]:.1f},{y+a[1]:.1f}"]
    return cmds + ["-stroke", "none"]
def save(name, args): run(args + ["-strip", "-define", "png:compression-level=9", f"{OUT}/{name}.png"]); print(name)
CENTER = (300, 120, 1000, 600)

# 1 nouvel-an : nuit marine, paillettes dorées, texte coin bas-droit
save("nouvel-an", ["-size", f"{W}x{H}", "radial-gradient:#1b2a52-#050a1a"] +
     dots(1, 520, ["#ffd76a", "#f6c445", "#fff3c4", "#c99a2e", "#ffffff"], 2.2, avoid=CENTER) +
     ["(", "-size", f"{W}x{H}", "xc:none"] + dots(2, 40, ["#ffe08a80", "#ffffff60"], 7) + [")", "-composite",
      "-font", F + "NotoSerif-LightItalic.ttf", "-pointsize", "40", "-fill", "#f3d27a", "-gravity", "SouthEast",
      "-annotate", "+48+40", "Bonne année 2027", "-gravity", "NorthWest"])
# 2 noel : rouge/vert profond + flocons
save("noel", ["-size", f"{W}x{H}", "gradient:#5c0b14-#0d3b22"] + flakes(3, 70, "#ffffff70", 13) +
     dots(4, 220, ["#ffffffb0", "#ffffff70"], 2.2) +
     ["-font", F + "NotoSerif-LightItalic.ttf", "-pointsize", "38", "-fill", "#f5e6c8", "-gravity", "SouthEast",
      "-annotate", "+48+40", "Joyeux Noël"])
# 3 neige : bleu glacé
save("neige", ["-size", f"{W}x{H}", "gradient:#9ec9e8-#2b5a86"] + flakes(5, 90, "#ffffffa0", 11) +
     dots(6, 420, ["#ffffffd0", "#ffffff90", "#eaf6ff"], 2.6))
# 4 synthwave
HZ = 446
grid = []
for i in range(15):
    y = HZ + i*i*2 + i*4; grid += ["-draw", f"line 0,{y} {W},{y}"]
for i in range(-12, 13):
    grid += ["-draw", f"line {W//2},{HZ} {W//2 + i*220},{H}"]
save("synthwave", ["-size", f"{W}x{HZ}", "gradient:#1a0533-#ff3d8b", "(", "-size", f"{W}x{H-HZ}", "xc:#14002b", ")", "-append",
     "-fill", "#ffcf4a", "-draw", f"circle {W//2},{HZ-10} {W//2+130},{HZ-10}", "-fill", "#14002b", "-draw", f"rectangle 0,{HZ} {W},{H}",
     "-stroke", "#ff4fd8", "-strokewidth", "2"] + grid)
# 5 noir élégant
save("noir", ["-size", f"{W}x{H}", "radial-gradient:#2a2a2e-#060607", "-attenuate", "0.25", "+noise", "Gaussian", "-blur", "0x0.4", "-depth", "8", "-colors", "64",
     "-fill", "#c9a45c30", "-draw", f"rectangle 0,{H-6} {W},{H}"])
# 6 violet néon
save("neon", ["-size", f"{W}x{H}", "radial-gradient:#3a0d63-#0b0217", "(", "-size", f"{W}x{H}", "xc:none", "-fill", "none",
     "-stroke", "#c84bff", "-strokewidth", "4", "-draw", f"roundrectangle 40,40 {W-40},{H-40} 30,30", "-blur", "0x6", ")", "-composite",
     "-fill", "none", "-stroke", "#ef9bff", "-strokewidth", "1.5", "-draw", f"roundrectangle 40,40 {W-40},{H-40} 30,30"])
# 7 crt scanlines
save("crt", ["-size", f"{W}x{H}", "radial-gradient:#124a36-#020806", "(", "-size", "1x3", "xc:#00000000", "-fill", "#00000080",
     "-draw", "point 0,2", "-write", "mpr:sl", "+delete", "-size", f"{W}x{H}", "tile:mpr:sl", ")", "-composite",
     "-background", "black", "-vignette", "0x160", "-depth", "8", "-colors", "128"])
# 8 pixel checkerboard
save("pixel", ["-size", "64x64", "xc:#1e2b4a", "-fill", "#2a3b63", "-draw", "rectangle 0,0 31,31", "-draw", "rectangle 32,32 63,63",
     "-write", "mpr:ck", "+delete", "-size", f"{W}x{H}", "tile:mpr:ck",
     "(", "-size", f"{W}x{H}", "gradient:#00000000-#000000b0", ")", "-composite"])
# 9 océan
save("ocean", ["-size", f"{W}x{H}", "gradient:#0a6e8a-#021626", "(", "-size", f"{W}x{H}", "xc:none"] +
     dots(7, 160, ["#ffffff30", "#bff4ff40"], 4, region=(0, 200, W, H)) + [")", "-composite"])
# 10 coucher de soleil
save("coucher-soleil", ["-size", f"{W}x{H}", "gradient:#ff9a3c-#3a1450", "-fill", "#ffd27a90", "-draw", f"circle {W-260},{H-170} {W-170},{H-170}",
     "-fill", "#1a0a24", "-draw", f"polygon 0,{H} 0,{H-90} 220,{H-150} 430,{H-80} 640,{H-140} 900,{H-60} {W},{H-120} {W},{H}"])
