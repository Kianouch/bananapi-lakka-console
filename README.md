# 🍌🎮 bananapi-lakka-console

<p align="center">
  <img alt="Banana Pi M1" src="https://img.shields.io/badge/board-Banana%20Pi%20M1-f7d117?style=for-the-badge">
  <img alt="Lakka 3.7" src="https://img.shields.io/badge/Lakka-3.7%20(A20)-3b82f6?style=for-the-badge">
  <img alt="RetroArch 1.9.14" src="https://img.shields.io/badge/RetroArch-1.9.14-555?style=for-the-badge">
  <img alt="Latest release" src="https://img.shields.io/github/v/tag/Kianouch/bananapi-lakka-console?label=latest&style=for-the-badge&color=22c55e">
  <img alt="MIT License" src="https://img.shields.io/badge/license-MIT-blue?style=for-the-badge">
</p>

Scripts and configuration that turn a **Banana Pi M1** (Allwinner A20, Mali-400) into an offline retro console
running **Lakka** (A20 community build 3.7, RetroArch 1.9.14), ready for non-technical players.
**No ROMs or BIOS are provided.**

## Features

| | |
|:-:|---|
| 💾 | One-command SD card flashing from dated, rollback-able releases |
| 🖥️ | Forced 720p60 for TVs, EDID/VESA variants for PC monitors (DVI/VGA) |
| 🔊 | HDMI and 3.5 mm jack audio, both at once or either one, with automatic fallback |
| 🕛 | Correct clock and timezone without an RTC battery |
| 🎮 | Plug-and-play gamepads: 340+ extra profiles, kernel 3.4 fixes, auto profile for unknown pads; player 1/2 by plug order |
| ⚡ | Fork-free background scripts: nothing steals CPU from the emulators |
| 🕹️ | Ready-made playlists, box art + snapshots downloader, light cores for the A20 |
| 🎨 | 12 menu looks: generated wallpapers, or flatux icons with a wallpaper per console |
| 🎬 | Demo mode: game videos with sound after 5 min idle (opt-in), even from an abandoned game (saved, then resumed), with a fix for RetroArch's video player freezing on 32-bit ARM (1.9.14 → 1.22.2, [details](docs/guide.md#why-the-built-in-player-froze-on-the-m1-and-why-a-basic-codec-was-not-enough)) |
| 🍸 | [Cocktails app](docs/guide.md#cocktails-app) (in French): 241 recipes with their sources, "what can I make?", bartender quiz |
| ⚙️ | Settings app: sound output and resolution with a gamepad, automatic rollback if the screen stays black |

## Quick start

Requirements on the Linux machine that writes the card: `bash`, `rsync`, `parted`, `e2fsprogs`, `git`,
`python3`, `sg3-utils` (optional, write-protect check), ImageMagick + Noto fonts (wallpapers).

```
git clone https://github.com/Kianouch/bananapi-lakka-console.git && cd bananapi-lakka-console
# download the Lakka image here (link + SHA-256: docs/guide.md#base-image)
python3 scripts/make-wallpapers.py          # generate storage/wallpapers/*.png
sudo scripts/update-joypads.sh              # optional: extra gamepad profiles
# put your games in storage/roms/<system>/  (nes, snes, megadrive, gba, psx, arcade…)
python3 scripts/make-playlists.py           # build storage/playlists/*.lpl
./release.sh "first build"                  # freeze storage/ into releases/…, point `current` at it
sudo ./flash-sd.sh /dev/sdX                 # flash a card (7–130 GB) from current/
```

More: [guide](docs/guide.md) (monitors, audio, releases, demo mode and the video player bug) ·
[cores](docs/cores.md) · [en français](docs/fr.md)

Credits: Lakka/RetroArch by the libretro team; A20 build by **mh287** (asdf288) — see [guide](docs/guide.md#base-image).
License: MIT ([LICENSE](LICENSE)); Lakka, RetroArch, cores and joypad profiles keep their own licenses.

## Changelog

| Version | Date | | What's new |
|:--|:--:|:-:|:--|
| **v0.13.0** 🆕 | 2026‑12‑22 ⁠-⁠ 23:49 | 🍸⁠🎬⁠🔊 | Cocktails app (241 sourced recipes, quiz), settings app, jack + HDMI sound together, menu music, demo after an abandoned game or app, boot-time self-repair |
| v0.12.0 | 2026‑12‑13 ⁠-⁠ 16:05 | 🎮⁠⚡⁠🎨 | Plug-and-play gamepads (SDL_GameControllerDB profiles, kernel 3.4 fixes, auto profile + re-announce), any input leaves the demo, faster scripts, flatux look, game artwork downloader |
| v0.11.2 | 2026‑12‑13 ⁠-⁠ 15:40 | 📚⁠🐛 | Docs: the video player bug affects RetroArch 1.9.14 → 1.22.2 on 32-bit ARM, fixed upstream after 1.22.2 |
| v0.11.1 | 2026‑12‑13 ⁠-⁠ 14:59 | 🛠️⁠🕛 | Code cleanup (demo script keeps only the final mode), 3 releases kept, menu clock hidden |
| v0.11.0 | 2026‑12‑13 ⁠-⁠ 04:12 | 🎬⁠🐛 | Demo videos finally play on the M1: one-byte fix for RetroArch's video player on 32-bit ARM, light clips, slideshow fallback |
| v0.10.1 | 2026‑12‑13 ⁠-⁠ 00:06 | 🕛⁠🐛 | Menu clock no longer shows UTC |
| v0.10.0 | 2026‑12‑12 ⁠-⁠ 23:55 | 🖥️⁠🔊 | PC monitor variants (EDID/VESA), jack audio, demo test mode |
| v0.9.0 | 2026‑12‑12 ⁠-⁠ 22:30 | 🎬 | Experimental demo mode |
| v0.8.0 | 2026‑12‑12 ⁠-⁠ 21:50 | 🎨 | 11 menu looks, generated wallpapers, `theme.sh` |
| v0.7.0 | 2026‑12‑12 ⁠-⁠ 21:15 | 🛠️ | Dated releases, rollback, deploy over SSH |
| v0.6.0 | 2026‑12‑12 ⁠-⁠ 20:40 | 🕛 | Clock without RTC battery, timezone |
| v0.5.0 | 2026‑12‑12 ⁠-⁠ 20:05 | 🛠️ | Playlist generator |
| v0.4.0 | 2026‑12‑12 ⁠-⁠ 19:35 | 🎮 | Extra gamepad profiles |
| v0.3.0 | 2026‑12‑12 ⁠-⁠ 19:10 | 📚 | Recommended light cores |
| v0.2.0 | 2026‑12‑12 ⁠-⁠ 18:40 | 🎮 | Menu combo, 4:3, 60 Hz, simplified menu |
| v0.1.0 | 2026‑12‑12 ⁠-⁠ 18:05 | 🖥️ | Forced 720p60, safe SD flashing |

<sub>🎬 demo · 🖥️ display · 🔊 audio · 🎮 gamepads & RetroArch · 🕛 clock · 🎨 looks · 🛠️ tooling · ⚡ performance · 📚 docs · 🐛 bug fix — full details in [CHANGELOG.md](CHANGELOG.md)</sub>
