# bananapi-lakka-console

Turn a **Banana Pi M1** (Allwinner A20, 1 GB RAM, ARMv7, Mali-400 GPU — OpenGL ES 2.0 only) into an
offline retro console that non-technical players can use, with **Lakka**.

> ⚠️ **No ROMs or BIOS files are provided.** This repository only contains scripts and configuration.
> Use games and BIOS dumps you are legally entitled to.

## Latest changes

**0.11.0** — **demo mode works on the M1** 🎬: root cause found — a 32-bit bug in RetroArch 1.9.14's built-in
video player froze every video after ~3 frames, whatever the codec. One-byte fix applied to a *copy* of RetroArch
used only by the demo (`scripts/patch-retroarch-demo.sh`), light 240p clips (`scripts/convert-videos.sh`),
software rendering, slideshow fallback.
**0.10.1** — fix: the menu clock showed UTC (newline in `.cache/timezone`).
**0.10.0** — PC/DVI monitors (EDID with 1024x768 fallback + ready-made `uEnv-*.txt` variants), analog jack audio
example, demo mode v3 with a one-shot test mode that tries 3 launch methods.
**0.9.0** — experimental demo mode, opt-in (random videos after 3 min idle in the menu, back to the menu on any input).
**0.8.0** — 11 menu looks with generated wallpapers, `theme.sh`.

Full history: [CHANGELOG.md](CHANGELOG.md).

## Base image

This project uses the Lakka community build for the A20 (Lakka-LibreELEC fork, Allwinner 3.4 kernel,
RetroArch 1.9.14) published by **mh287** (GitHub **asdf288**,
[libretro forum thread](https://forums.libretro.com/t/lakka-image-for-banana-pi-m1/32244)):

- Release: https://github.com/asdf288/Lakka-LibreELEC/releases/tag/v3.7-legacy-devel1
- File: `Lakka-A20.arm-3.7-devel-20211229175200-ae8ab62-bananapi.img.gz`
- SHA-256: `ccb94d329112d0e60c58193b00450e0650167c4e22a9f10a7b237e59bcd23861` (checked by `flash-sd.sh`)

Put the `.img.gz` next to the scripts (or set `LAKKA_IMG=/path/to/it`).

## Quick start

Requirements on the Linux machine that writes the card: `bash`, `rsync`, `parted`, `e2fsprogs`, `git`,
`python3`, `sg3-utils` (optional, write-protect check), ImageMagick + Noto fonts (wallpapers).

```
git clone https://github.com/Kianouch/bananapi-lakka-console.git && cd bananapi-lakka-console
# download the Lakka image here (see above)
python3 scripts/make-wallpapers.py          # generate storage/wallpapers/*.png
sudo scripts/update-joypads.sh              # optional: extra gamepad profiles
# put your games in storage/roms/<system>/ (nes, snes, megadrive, mastersystem, gb, gbc, gba, psx, arcade, intellivision)
python3 scripts/make-playlists.py           # build storage/playlists/*.lpl
./release.sh "first build"                  # freeze storage/ into releases/…, point `current` at it
sudo ./flash-sd.sh /dev/sdX                 # flash a card (7–130 GB) from current/
```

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

## Audio through the 3.5 mm jack

The image's `/etc/asound.conf` sends the ALSA default device to HDMI (`sunxisndhdmi`). alsa-lib also reads
`/storage/.config/asound.conf` **after** it (see `/usr/share/alsa/alsa.conf` in the image), and RetroArch's ALSA
driver uses `default` when `audio_device` is empty, so copying [examples/asound-jack.conf](examples/asound-jack.conf)
to `/storage/.config/asound.conf` moves the sound to the analog codec (`sunxicodec`). If there is no sound, check
the card name with `aplay -l` and the volume with `amixer -c sunxicodec`.

## Light cores

See [docs/cores.md](docs/cores.md): fceumm (NES), snes9x2005 (SNES), picodrive (Mega Drive / Master System),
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

## Clock without RTC

The M1 has no RTC battery, so an offline console boots on 1 January. `fakeclock.sh` restores the last saved
time at boot and saves it every 60 s (atomic write). The clock is therefore late by the time the console was
switched off; `flash-sd.sh` seeds it with the flash time. With a network cable, systemd-timesyncd fixes it.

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

## Demo mode (validated on hardware, v0.11)

**Off by default.** After 3 min without input in the menu (no game loaded), random game videos play full screen
with sound; any gamepad input brings the menu back. Never runs during a game (a game counts as running when a
`*_libretro.so` is mapped in the RetroArch process). Timers use `/proc/uptime`, so the `fakeclock.sh` jump at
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

Other details handled by `attract.sh`:
- the player's GL path crashes on the Mali-400, so `attract-swrender.cfg` forces software frames
  (`driver_switch_enable=false` + an unknown driver name: `SET_HW_RENDER` is refused, RetroArch falls back to `gl`);
- each clip is cut at 26 s and `load_dummy_on_core_shutdown=false`, so the bare menu never shows between clips;
- RetroArch's own screensaver is pushed to 600 s while the demo is enabled;
- 3 failed clips in a row → switches to a slideshow of `/storage/thumbnails/*/Named_Snaps/*.png`;
- config saved before the demo and restored before the menu comes back; logs in `/storage/logs/attract*.log`;
- test mode (`attract.test`): one attempt per boot through the variants in `VARIANTS`, winner in `attract.winner`.

## Credits

- Lakka / LibreELEC and RetroArch: the libretro team and contributors — https://www.lakka.tv, https://www.libretro.com
- Lakka A20 community build: **mh287** (GitHub **asdf288**) — announcement thread
  https://forums.libretro.com/t/lakka-image-for-banana-pi-m1/32244, images at
  https://github.com/asdf288/Lakka-LibreELEC/releases/
- Gamepad profiles: https://github.com/libretro/retroarch-joypad-autoconfig

## License

MIT — see [LICENSE](LICENSE). Lakka, RetroArch, the cores and the joypad profiles keep their own licenses.

---

## En français

Transformer un **Banana Pi M1** en console rétro hors ligne sous **Lakka** (build communautaire 3.7 publié par
asdf288, lien et SHA-256 ci-dessus). Le dépôt ne contient que des scripts et de la configuration :
**aucune ROM ni aucun BIOS fourni**.

- **Écran noir** : les anciens builds sortent en 720p **50 Hz**, refusé par beaucoup d'écrans PC.
  `config/uEnv.txt` force le **720p60** (TV). Écran PC (DVI, ou VGA avec un adaptateur **actif**) : copier
  `uEnv-auto.txt` sur `uEnv.txt` (EDID, repli 1024x768). 1440x900 ne peut venir que de l'EDID.
- **Son par le jack** : copier `examples/asound-jack.conf` dans `/storage/.config/asound.conf`. Vérifiez aussi l'alimentation (5 V 2 A, câble court).
- **Démarrage rapide** : `make-wallpapers.py` → jeux dans `storage/roms/<système>/` → `make-playlists.py` →
  `./release.sh "note"` → `sudo ./flash-sd.sh /dev/sdX`.
- **Mises à jour** : `vim storage/…` → `./release.sh "note"` → `./deploy.sh <ip>` (M1 en réseau) ou reflash ;
  `./rollback.sh` pour revenir en arrière.
- **Heure** : pas de pile RTC → `fakeclock.sh` mémorise l'heure toutes les 60 s ; fuseau dans `storage/.cache/timezone`.
- **Looks** : 11 thèmes, `nouvel-an` par défaut, `theme.sh <nom>` sur la console.
- **Mode démo** (**validé sur le M1**, désactivé par défaut) : vidéos aléatoires avec le son après 3 min
  d'inactivité au menu, retour au menu à la moindre touche, jamais pendant une partie. Le lecteur vidéo de
  RetroArch 1.9.14 se figeait après ~3 images sur ARM 32 bits (modulo signé dans `video_buffer.c`, quel que soit
  le codec) : `scripts/patch-retroarch-demo.sh` crée sur la console une copie corrigée (1 octet, SHA-256 vérifié)
  utilisée uniquement par la démo. Vidéos : `scripts/convert-videos.sh`, puis `touch /storage/.config/attract.enabled`.
- **Cœurs légers** : voir `docs/cores.md`.
