#!/usr/bin/env python3
"""Generate RetroArch (1.9.x, JSON v1.5) playlists from storage/roms/<system>/.

Usage: make-playlists.py [storage_dir]   (default: ../storage next to this script)

Paths written in the playlists are the ones seen on the device (/storage/...).
Cores are the light ones that run full speed on the Allwinner A20 / Mali-400.
Labels = file name without extension. Edit SYSTEMS to add your own.
"""
import json
import os
import sys

SYSTEMS = {
    # folder: (playlist name, core, core display name, extensions)
    "nes": ("Nintendo - Nintendo Entertainment System", "fceumm", "FCEUmm", {".nes"}),
    "snes": ("Nintendo - Super Nintendo Entertainment System", "snes9x2005", "Snes9x 2005", {".smc", ".sfc"}),
    "megadrive": ("Sega - Mega Drive - Genesis", "picodrive", "PicoDrive", {".bin", ".smd", ".md", ".gen"}),
    "mastersystem": ("Sega - Master System - Mark III", "picodrive", "PicoDrive", {".sms"}),
    "gb": ("Nintendo - Game Boy", "gambatte", "Gambatte", {".gb"}),
    "gbc": ("Nintendo - Game Boy Color", "gambatte", "Gambatte", {".gbc"}),
    "gba": ("Nintendo - Game Boy Advance", "gpsp", "gpSP", {".gba"}),
    "psx": ("Sony - PlayStation", "pcsx_rearmed", "PCSX-ReARMed", {".cue", ".pbp", ".chd"}),
    "arcade": ("FBNeo - Arcade Games", "fbneo", "FinalBurn Neo", {".zip"}),
    "intellivision": ("Mattel - Intellivision", "freeintv", "Mattel - Intellivision (FreeIntv)", {".int", ".bin", ".rom"}),
}
# BIOS archives that live next to arcade games but are not games
SKIP = {"neogeo.zip", "naomi.zip", "naomi2.zip", "naomigd.zip"}


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    storage = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, "..", "storage"))
    out_dir = os.path.join(storage, "playlists")
    os.makedirs(out_dir, exist_ok=True)
    for folder, (name, core, core_name, exts) in SYSTEMS.items():
        root = os.path.join(storage, "roms", folder)
        if not os.path.isdir(root):
            continue
        items = []
        for dp, _, files in os.walk(root):
            for f in files:
                if os.path.splitext(f)[1].lower() not in exts or f.lower() in SKIP:
                    continue
                rel = os.path.relpath(os.path.join(dp, f), storage)
                items.append({
                    "path": "/storage/" + rel.replace(os.sep, "/"),
                    "label": os.path.splitext(f)[0].strip(),
                    "core_path": f"/tmp/cores/{core}_libretro.so",
                    "core_name": core_name,
                    "crc32": "DETECT",
                    "db_name": name + ".lpl",
                })
        items.sort(key=lambda i: i["label"].lower())
        doc = {"version": "1.5", "default_core_path": f"/tmp/cores/{core}_libretro.so",
               "default_core_name": core_name, "label_display_mode": 0, "right_thumbnail_mode": 0,
               "left_thumbnail_mode": 0, "sort_mode": 0, "items": items}
        with open(os.path.join(out_dir, name + ".lpl"), "w", encoding="utf-8") as fh:
            json.dump(doc, fh, indent=2, ensure_ascii=False)
            fh.write("\n")
        print(f"{name}: {len(items)} games")


if __name__ == "__main__":
    main()
