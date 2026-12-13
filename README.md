# bananapi-lakka-console

Scripts and configuration that turn a **Banana Pi M1** (Allwinner A20, Mali-400) into an offline retro console
running **Lakka** (A20 community build 3.7, RetroArch 1.9.14), ready for non-technical players.
**No ROMs or BIOS are provided.**

## Features

- One-command SD card flashing from dated, rollback-able releases
- Display fixes: forced 720p60 for TVs, EDID/VESA variants for PC monitors (DVI/VGA)
- Analog jack audio option
- Clock without RTC battery, local timezone
- Gamepad profiles, ready-made playlists, recommended light cores
- 11 menu looks with generated wallpapers
- Demo mode: game videos with sound after 3 min idle in the menu (opt-in, includes a fix for RetroArch's built-in player on 32-bit ARM)

## Quick start

Requirements on the Linux machine that writes the card: `bash`, `rsync`, `parted`, `e2fsprogs`, `git`,
`python3`, `sg3-utils` (optional, write-protect check), ImageMagick + Noto fonts (wallpapers).

```
git clone https://github.com/Kianouch/bananapi-lakka-console.git && cd bananapi-lakka-console
# download the Lakka image here (link + SHA-256: docs/guide.md#base-image)
python3 scripts/make-wallpapers.py          # generate storage/wallpapers/*.png
sudo scripts/update-joypads.sh              # optional: extra gamepad profiles
# put your games in storage/roms/<system>/ (nes, snes, megadrive, mastersystem, gb, gbc, gba, psx, arcade, intellivision)
python3 scripts/make-playlists.py           # build storage/playlists/*.lpl
./release.sh "first build"                  # freeze storage/ into releases/…, point `current` at it
sudo ./flash-sd.sh /dev/sdX                 # flash a card (7–130 GB) from current/
```

More: [guide](docs/guide.md) (monitors, audio, releases, demo mode and the video player bug) ·
[cores](docs/cores.md) · [en français](docs/fr.md)

Credits: Lakka/RetroArch by the libretro team; A20 build by **mh287** (asdf288) — see [guide](docs/guide.md#base-image).
License: MIT ([LICENSE](LICENSE)); Lakka, RetroArch, cores and joypad profiles keep their own licenses.

## Changelog

- **0.11.0** (2026-12-13) — Demo mode works on the M1: fix for the built-in video player freezing on 32-bit ARM (`scripts/patch-retroarch-demo.sh`), light clips (`scripts/convert-videos.sh`), slideshow fallback.
- **0.10.1** (2026-12-13) — Menu clock showed UTC: timezone file written without trailing newline.
- **0.10.0** (2026-12-12) — PC monitor `uEnv-*.txt` variants (EDID/VESA), jack audio example, demo test mode.
- **0.9.0** (2026-12-12) — Experimental demo mode (opt-in).
- **0.8.0** (2026-12-12) — 11 menu looks, generated wallpapers, `theme.sh`.
- **0.7.0** (2026-12-12) — Dated releases, rollback, deploy over SSH.
- **0.6.0** (2026-12-12) — Clock without RTC (`fakeclock.sh`), timezone.
- **0.5.0** (2026-12-12) — Playlist generator.
- **0.4.0** (2026-12-12) — Extra gamepad profiles.
- **0.3.0** (2026-12-12) — Recommended light cores.
- **0.2.0** (2026-12-12) — RetroArch overrides (menu combo, 4:3, 60 Hz, simplified menu).
- **0.1.0** (2026-12-12) — Forced 720p60, safe SD flashing script.

Details: [CHANGELOG.md](CHANGELOG.md).
