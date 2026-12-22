# Guide

Details behind the short [README](../README.md).

## Base image

This project uses the Lakka community build for the A20 (Lakka-LibreELEC fork, Allwinner 3.4 kernel,
RetroArch 1.9.14) published by **mh287** (GitHub **asdf288**,
[libretro forum thread](https://forums.libretro.com/t/lakka-image-for-banana-pi-m1/32244)):

- Release: https://github.com/asdf288/Lakka-LibreELEC/releases/tag/v3.7-legacy-devel1
- File: `Lakka-A20.arm-3.7-devel-20211229175200-ae8ab62-bananapi.img.gz`
- SHA-256: `ccb94d329112d0e60c58193b00450e0650167c4e22a9f10a7b237e59bcd23861` (checked by `flash-sd.sh`)

Put the `.img.gz` next to the scripts (or set `LAKKA_IMG=/path/to/it`).

## Black screen? 720p50 → forced 720p60

With older builds of this image the HDMI mode comes from `script.bin` (`[disp_init] screen0_output_mode = 4`,
i.e. **720p at 50 Hz**) and nothing on the kernel command line overrides it. Many PC monitors refuse 720p50 and
stay black. Newer builds pass `disp.screen0_output_mode=EDID:1280x1024p60`, whose fallback (1280x1024) is a
monitor mode that many TVs refuse.

`config/uEnv.txt` forces **`disp.screen0_output_mode=1280x720p60`**: accepted by virtually every TV and HDMI
monitor, and the lightest mode for the Mali-400.

The M1 is also picky about power: a weak charger or a thin/long micro-USB cable gives a black screen with the
LED off. Use a good 5 V / 2 A supply and a short cable.

## PC monitors (DVI / VGA): let EDID decide

The default `uEnv.txt` (720p60) suits TVs. For a PC monitor, copy **`uEnv-auto.txt`** over `uEnv.txt` on the
FAT partition (readable from any PC): `disp.screen0_output_mode=EDID:1024x768p60` reads the monitor's EDID
(DDC goes through a passive HDMI→DVI adapter) and uses its native mode; if EDID cannot be read it falls back to
1024x768 at 60 Hz, which every PC monitor accepts.

Modes you can **force** must exist in the 3.4 kernel's tables (checked in the A20 build's kernel binary): the
sunxi HDMI timing table (480p/576p, 720p, 1080i/p, 1360x768, 1280x1024) and the fbdev modedb/VESA tables
(1024x768, 1280x1024, 1366x768, 1680x1050, 1280x800, 1920x1200…). **1440x900 is in none of them**: such a
monitor only gets its native mode through EDID. Ready-made forced variants: `uEnv-tv.txt` (1280x720p60),
`uEnv-1024x768.txt`, `uEnv-1280x1024.txt`, `uEnv-1360x768.txt`, `uEnv-1366x768.txt`, `uEnv-1680x1050.txt`.
`hdmi.audio=EDID:0` keeps HDMI audio off when the sink (a DVI monitor) does not declare any, which keeps the
signal plain DVI.

**VGA** needs an **active** HDMI→VGA converter (ideally USB-powered); passive HDMI-VGA cables cannot work.
No audio over VGA: use the jack.

## Audio

`son.sh both | jack | hdmi` (over SSH, or the settings app) picks the output; `both` is the default. The choice is
re-applied at boot, with a fallback to the other card if one is missing. How it works:

The image's `/etc/asound.conf` sends the ALSA default device to HDMI (`sunxisndhdmi`). alsa-lib also reads
`/storage/.config/asound.conf` **after** it (see `/usr/share/alsa/alsa.conf` in the image), and RetroArch's ALSA
driver uses `default` when `audio_device` is empty, so `son.sh` copies one of the `asound.conf.*` files
to `/storage/.config/asound.conf` (`sunxicodec` = analog codec, the jack). If there is no sound, check
the card name with `aplay -l` and the volume with `amixer -c sunxicodec`.

## Light cores

See [docs/cores.md](cores.md): fceumm (NES), snes9x2005 (SNES), picodrive (Mega Drive / Master System),
gambatte (GB/GBC), gpsp (GBA), pcsx_rearmed (PS1), fbneo (arcade), freeintv (Intellivision).
Not recommended: N64, Dreamcast/Naomi, PSP, Saturn.

## Layout

```
config/uEnv.txt                     boot parameters (720p60, TV)
config/uEnv-*.txt                   variants: auto (EDID, 1024x768 fallback), tv, 1024x768, 1280x1024, …
storage/                            mirror of /storage on the device (your working draft)
  .config/retroarch-overrides.cfg   RetroArch keys applied on top of Lakka's default retroarch.cfg
  .config/autostart.sh              starts fakeclock.sh and attract.sh in the background
  .config/fakeclock.sh              clock kept across reboots (no RTC battery, no network)
  .config/attract.sh                demo mode + attract-*.cfg (see "Demo mode")
  .config/son.sh, asound.conf.*     sound output (jack, HDMI or both)
  .config/reglages.sh, screen.sh    settings app back end, display mode change without a PC
  .config/musique-menu.sh           menu music (put MP3s in /storage/musique-menu)
  .config/garde.sh, health.sh       boot-time repair (from .config/reference/, if you create it), power/temperature log
  roms/bar, roms/reglages           Lutro apps: cocktails, settings
  .config/theme.sh                  switch menu look on the device
  .cache/timezone                   TIMEZONE=Europe/Paris (change it)
  themes/*.cfg                      11 menu looks
scripts/                            update-joypads.sh, make-playlists.py, make-wallpapers.py
docs/cores.md                       recommended cores
examples/                           playlist format (fictional game)
release.sh / rollback.sh            dated releases + `current` symlink
flash-sd.sh                         flash a card from current/
deploy.sh                           push current/ to a running M1 over SSH
```

## Workflow: dated releases

```
vim storage/...                       # edit the draft
./release.sh "what changed"           # releases/YYYY-MM-DD_HHMM/ (read-only, hardlinked to the previous one),
                                      # `current` -> it, and a CHANGELOG entry listing changed files
sudo ./flash-sd.sh /dev/sdX           # new card from current/      — or —
./deploy.sh <m1-ip> [--full]          # running M1 on the network (Lakka SSH login: root / root)
./rollback.sh [release]               # list releases / point current at an older one
```

`flash-sd.sh` refuses anything that is not **USB removable media**, sizes outside 7–130 GB (`--max-gb N`),
md/loop/nvme/dm devices, any disk listed in `FORBIDDEN_DISKS="sdX sdY"`, partitions mounted elsewhere and
write-protected cards; you must type the device name (or pass `--yes`). It then checks the image SHA-256,
writes it, checks the KERNEL/SYSTEM md5, builds `retroarch.cfg` = image default + overrides, grows the data
partition, installs `uEnv.txt` and copies `storage/`.

`release.sh` keeps the 3 newest releases (`KEEP=3 ./release.sh "note"` to change it); the release `current` points to is never removed.

## Clock without RTC

The M1 has no RTC battery, so an offline console boots on 1 January. `fakeclock.sh` restores the last saved
time at boot and saves it every 5 min (atomic write). The clock is therefore late by the time the console was
switched off; `flash-sd.sh` seeds it with the flash time. With a network cable, systemd-timesyncd fixes it.

The menu clock is hidden (`menu_timedate_enable = "false"` in `retroarch-overrides.cfg`): without an RTC battery it is only as good as `fakeclock.sh`.

## Menu looks

`nouvel-an` (default: midnight blue, gold sparkles, "Bonne année 2027"), `noel`, `neige`, `neige-animee`
(animated "simple snow" shader), `synthwave`, `noir`, `neon`, `crt`, `pixel`, `ocean`, `coucher-soleil`.
Wallpapers are generated by `scripts/make-wallpapers.py` (ImageMagick, no third-party images).

- On the device: `/storage/.config/theme.sh` lists the looks, `/storage/.config/theme.sh noel` applies one.
- From the menu: Settings → User Interface → Appearance → Background.

Values checked against RetroArch v1.9.14 (`menu/menu_defines.h`, `menu/drivers/xmb.c`):
`xmb_theme` 0 monochrome · 1 flatui · 2 retroactive · 3 pixel · 4 neoactive · 5 systematic · 6 dot-art · 8 retrosystem;
`menu_shader_pipeline` 0 wallpaper · 1 simple ribbon · 2 ribbon · 3 simple snow · 4 snow · 5 bokeh · 6 snowflake;
`xmb_menu_color_theme` 10 = wallpaper. With a shader pipeline > 0 and a colour theme ≠ 10 the wallpaper is
not drawn, so wallpaper looks use pipeline 0. On the Mali-400, stick to the "simple" shaders.


`flatux` look: `python3 scripts/make-look-flatux.py /path/to/retroarch-assets` copies the flatux icon set to
`storage/assets/xmb/custom` (loaded by `xmb_theme = "7"`, Custom) and builds per-console "posterized" wallpapers
(`menu_dynamic_wallpaper_enable`), cropped to 1280×720. `theme.sh flatux`; every other look sets
`menu_dynamic_wallpaper_enable = "false"`. `scripts/preview-looks.py` renders simulated previews.

## Gamepads: plug and play

`sudo scripts/update-joypads.sh` fills `storage/joypads/udev/` (overlaid on the image's profiles):
1. upstream RetroArch profiles missing from the image;
2. `joypads-a20/udev/`: fixes for **kernel 3.4** — DS3 (USB) keeps the raw button order, DS4 v2 and DualSense
   have no `hid-sony` support and use the generic HID order, and every profile for `0079:0011` (the DragonRise
   chip of most cheap SNES pads and adapters) gets the SNES layout instead of Genesis/Saturn ones;
3. `sdl_VVVV_PPPP.cfg`: every pad of [SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)
   (Linux entries, zlib) whose vendor:product still has no profile, converted by `scripts/sdl2retroarch.py`
   (SDL's Xbox-style positions → RetroArch's SNES-style ones; on the 112 pads that also have an official profile,
   80 convert identically, the others mostly differ by an A/B or X/Y convention).

On the console:
- `joyauto.sh` (autostart): a pad that still matches nothing gets a generic SNES-style profile
  (`auto_VVVV_PPPP.cfg`, 8 or ≥10 buttons, hat or axes), then is re-announced to RetroArch through udev, so it works
  at once. ~20 s after RetroArch starts, all joysticks are re-announced once (dongles plugged in at boot are not
  always seen). Players follow detection order: first pad = player 1, second = player 2. Log: `/storage/logs/joyauto.log`.
- `inputlog.sh` (autostart): for 10 min after boot, logs USB ids, input devices, kernel and RetroArch autoconfig
  messages, and the first event of each device, to `/storage/logs/input.log`.

What works on this kernel (USB, no Bluetooth on the M1): Xbox 360 wired / wireless receiver (`xpad`), DS3, DS4,
Switch-style wired pads (PowerA, Hori), 8BitDo, generic HID pads. Not: Xbox One / Series (no GIP in `xpad` 3.4),
official Switch Pro (needs a handshake). DualSense: profile fixed, untested.

## Cocktails app

![Cocktails app](cocktails.png)

`storage/roms/bar` is a small Lua app (in French) for the Lutro core already in the image. Tick what is in the bar,
and it lists what you can make. Every recipe shows its source (French bartending school documents, IBA, The Savoy
Cocktail Book…); the only exception is marked as a house creation. Data files are plain Lua in `data/`.
Copy [examples/Bar.lpl](../examples/Bar.lpl) to `storage/playlists/` to get a "Bar" tab. The settings app
(`storage/roms/reglages/main.lua`) is added the same way. Tested under qemu-arm with `scripts/bar-test.sh`.

## Game artwork

`python3 scripts/fetch-thumbnails.py` downloads box art, title screens and snapshots from
[libretro-thumbnails](https://github.com/libretro-thumbnails) for every playlist entry (tolerant name matching,
best region, never overwrites, lists what it could not find), resized to 512 px wide for the Mali-400.
`menu_thumbnails = "3"` (box art) and `menu_left_thumbnails = "1"` (snapshot) are in `retroarch-overrides.cfg`.
Check near-name matches by eye; hand fixes go in an optional `overrides.json`.

## Performance notes

The console scripts run beside the emulators on a dual-core A20, so their loops avoid forks: `/proc/uptime`,
pid files and `/proc/PID/stat` are read with shell builtins, and each input reader writes at most one timestamp
per second (a pad can send hundreds of events per second in a game; measured in a simulation: 21,178 → 293 forks
in 30 s at 100 events/s). The demo binary's SHA-256 is checked after the boot delay, not while RetroArch starts;
the verbose player log is only read when it changed; diagnostics run under `nice`; `fakeclock.sh` no longer
calls a global `sync` every minute. RetroArch settings are unchanged (nothing that alters games' picture,
sound or latency). Autoconfig parsing happens in a RetroArch background task at hotplug, so the extra profiles
do not block the menu.

## Demo mode (validated on hardware, v0.11)

**Off by default.** After 5 min without input in the menu (or in the Cocktails app), random game videos play full screen
with sound; any key or button of any input device (even an unconfigured pad or a keyboard), or plugging one in,
brings the menu back. A game untouched for 10 min is saved, closed, and resumed at its next launch
(needs `network_cmd_enable` and `savestate_auto_load`, both in `retroarch-overrides.cfg`); if it cannot be saved, no demo. Timers use `/proc/uptime`, so the `fakeclock.sh` jump at
boot does not matter.

Setup:
1. On your PC: put clips in `storage/videos/<system>/*.mp4`, then run `scripts/convert-videos.sh` →
   `storage/videos-lite/<system>/*.mp4` (H.264 Constrained Baseline 240p 30 fps + MP3). Release/flash as usual.
2. On the console, over SSH, once: `sh /path/to/patch-retroarch-demo.sh` (copy it to `/storage` first) →
   creates `/storage/bin/retroarch-demo`.
3. `touch /storage/.config/attract.enabled`, then `reboot`.

### Why the built-in player froze on the M1 (and why a basic codec was not enough)

`cores/libretro-ffmpeg/video_buffer.c`, `video_buffer_return_open_slot()`:
`head--; head %= capacity;` with `head` an `int64_t` and `capacity` a `size_t`. On 32-bit ARM `size_t` is 32 bits,
so the `%` is done **signed**: `-1 % 4 == -1`. The decoder thread then reads `status[-1]`, never sees a free
slot again and spins, while `retro_run()` waits forever for the next frame. It happens as soon as the 4-slot
ring wraps (every packet ends with an `EAGAIN` that hands a slot back), i.e. after ~3 frames, with any codec,
with or without audio, GL or software path. On 64-bit PCs the `%` is unsigned and `(2^64-1) % 4 == 3` happens to
be correct, which is why it goes unnoticed. Reproduced off-device by running the Lakka A20 `retroarch` binary
under `qemu-arm` (null video/audio, `--max-frames`): stock binary stuck before frame 60, patched binary plays.

The fix changes the single `bl __aeabi_ldivmod` of that function into `bl __aeabi_uldivmod` (same calling
convention, unsigned reduction gives the right slot). It is one byte, at file offset `0x272be4` (`0x1a` → `0x0b`),
of the exact binary of the Lakka A20 3.7 build (SHA-256 checked before and after). `/usr/bin/retroarch` is never
touched: menu and games keep the stock binary; `attract.sh` only uses `/storage/bin/retroarch-demo` when its
SHA-256 matches.

**Affected versions:** the same code is in every RetroArch release from 1.9.14 to **1.22.2** (latest at the time of
writing), so any build on **32-bit ARM** that plays videos with the built-in player (`libretro-ffmpeg`) can freeze the
same way. RetroArch's development branch has since merged `video_buffer.c` into `ffmpeg_core.c` and computes
`(head + capacity - 1) % capacity`, which fixes it: there is nothing to send upstream. `patch-retroarch-demo.sh`
only targets the binary of this Lakka A20 image (it refuses any other SHA-256); for another build, the same
`ldivmod` → `uldivmod` change applies, at a different offset.

Other details handled by `attract.sh`:
- the player's GL path crashes on the Mali-400, so `attract-swrender.cfg` forces software frames
  (`driver_switch_enable=false` + an unknown driver name: `SET_HW_RENDER` is refused, RetroArch falls back to `gl`);
- each clip is cut at 26 s and `load_dummy_on_core_shutdown=false`, so the bare menu never shows between clips;
- RetroArch's own screensaver is turned off while the demo is enabled;
- 3 failed clips in a row → switches to a slideshow (3 failed slides → demo disabled) of `/storage/thumbnails/*/Named_Snaps/*.png`;
- config saved before the demo and restored before the menu comes back; logs in `/storage/logs/attract*.log`;
- `attract.mode` holds `video` (default) or `slides`; delete it to go back to videos.
