# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

<!-- release.sh adds local release entries right below this line -->

## [0.13.0] - 2026-12-22 - 23:49
### Added
- Cocktails app (`storage/roms/bar`, Lua for the Lutro core, in French): 241 recipes, each showing its source,
  search by available ingredients or by spirit, the French bartender exam list, a quiz.
- Settings app (`storage/roms/reglages` + `reglages.sh`): sound output and resolution, reverted if nobody confirms.
- `son.sh`: jack + HDMI at the same time (default), or one of them, with ALSA mixing, self-test and fallback.
- `musique-menu.sh` / `musique-touches.py`: shuffled MP3s in the menu (your own files), previous/next on L2/R2.
- `screen.sh`: next display mode after two short power cycles. `garde.sh`: boot-time repair of truncated files.
- `health.sh`, `padcapture.sh`: power/temperature log and raw gamepad capture for diagnostics.
- `scripts/bar-test.sh`, `scripts/bar-fonts.py`: run the app off-device under qemu-arm; build its bitmap fonts.
### Changed
- Demo after 5 min instead of 3; gamepad noise no longer counts as activity (`attract-watch.py`).
- A game left alone for 10 min is saved and closed, the demo starts, and the game resumes at its next launch.
- `joyauto.sh` rejects a vendor:product profile that does not fit the real pad. Clock saved every 5 min.
### Fixed
- The demo never started from the Cocktails app: Lutro has no save states, so the app is now simply closed
  (tested under qemu-arm, not yet on the board).
- A core left in memory after "Close Content" no longer blocks the demo.

## [0.12.0] - 2026-12-13 - 16:05
### Added
- Plug-and-play gamepads: `scripts/sdl2retroarch.py` turns SDL_GameControllerDB (Linux, zlib) into RetroArch udev
  profiles for every pad that has none (341 at the time of writing); `joypads-a20/udev/` fixes profiles for the
  board's kernel 3.4 (DS3 USB, DS4 v2, DualSense, DragonRise `0079:0011` = SNES layout); `update-joypads.sh` applies both.
- `joyauto.sh`: generic SNES-style profile for an unknown pad, re-announced at once through udev; all joysticks
  re-announced once ~20 s after RetroArch starts.
- `inputlog.sh`: 10-minute input/USB diagnostics after boot (`/storage/logs/input.log`).
- `flatux` look (`scripts/make-look-flatux.py`, `storage/themes/flatux.cfg`): flatux icons as the Custom XMB theme
  and a wallpaper per console; `scripts/preview-looks.py` for simulated previews.
- `scripts/fetch-thumbnails.py`: box art, title screens and snapshots from libretro-thumbnails for every playlist
  entry (tolerant matching, 512 px); box art shown first, snapshot second (`retroarch-overrides.cfg`).
### Changed
- Demo: any key/button of any input device, even an unconfigured pad or a keyboard, or plugging one in, brings
  the menu back (a pad plugged in during a clip used to be ignored).
- Performance: builtins instead of forks in every loop, one activity timestamp per second per device
  (21,178 → 293 forks in 30 s at 100 events/s; demo loop 773 → 198), SHA-256 check after the boot delay, player
  log read only when it changed, diagnostics under `nice`, no global `sync` in `fakeclock.sh`, `release.sh`
  compares size+mtime instead of checksumming every file.
- Other looks set `menu_dynamic_wallpaper_enable = "false"`.

## [0.11.2] - 2026-12-13 - 15:40
### Documentation
- The video player bug fixed in 0.11.0 is in every RetroArch release from 1.9.14 to 1.22.2 on 32-bit ARM; RetroArch's
  development branch fixes it (`(head + capacity - 1) % capacity` in `ffmpeg_core.c`). `patch-retroarch-demo.sh`
  only targets this Lakka A20 binary. Noted in `docs/guide.md`, `docs/fr.md` and the README.

## [0.11.1] - 2026-12-13 - 14:59
### Changed
- `attract.sh` cleaned up: only the final demo mode is left, with the same behaviour as 0.11.0. The test mode,
  the launch variants and `attract-safe.cfg` are gone. `attract.mode` (`video`/`slides`) replaces `attract.winner`.
- `release.sh` keeps the 3 newest releases (`KEEP`) and never removes the one `current` points to.
- Menu clock hidden by default (`menu_timedate_enable = "false"`): no RTC battery on the M1.
### Fixed
- shellcheck warnings in `flash-sd.sh`, `theme.sh`, `screen.sh`, `convert-videos.sh`.

## [0.11.0] - 2026-12-13 - 04:12
### Fixed
- **Demo videos froze after ~3 frames on the M1, whatever the codec.** Root cause: in RetroArch 1.9.14
  `cores/libretro-ffmpeg/video_buffer.c`, `video_buffer_return_open_slot()` does `head--; head %= capacity;`
  with `head` an `int64_t` and `capacity` a `size_t`; on 32-bit ARM the modulo is signed, `head` becomes -1,
  the decoder spins on `status[-1]` and `retro_run()` waits forever. Harmless on 64-bit PCs, hence unnoticed.
  Reproduced with the Lakka A20 binary under `qemu-arm`; fixed and validated on the real board.
- Stars screensaver could start before the demo: it is pushed to 600 s while the demo is enabled.
- Bare menu with the default background shown at the end of each clip: clips are cut at 26 s and
  `load_dummy_on_core_shutdown=false` in the demo config.
### Added
- `scripts/patch-retroarch-demo.sh` (run on the console): creates `/storage/bin/retroarch-demo`, a copy of
  `/usr/bin/retroarch` with one byte changed (`bl __aeabi_ldivmod` → `bl __aeabi_uldivmod`), SHA-256 checked
  before and after. The stock binary is never modified; only the demo uses the copy.
- `scripts/convert-videos.sh`: H.264 Constrained Baseline 240p 30 fps + MP3 clips into `storage/videos-lite/`.
- `attract-swrender.cfg`: forces the player's software path (its GL path crashes on the Mali-400).
- `attract-image.cfg` + slideshow fallback of `Named_Snaps` screenshots after 3 failed clips in a row.
- Freeze detection in test mode (log scan + CPU time); test variants S/U/T/X/Y/P.
### Changed
- Demo uses `videos-lite` clips with sound by default (variant T); config saved before and restored after the demo.

## [0.10.1] - 2026-12-13 - 00:06
### Fixed
- Wrong date/time in the RetroArch menu (UTC shown instead of local time): RetroArch 1.9.14 reads
  `/storage/.cache/timezone` with `filestream_gets()` and keeps the trailing newline, so `TZ` became
  `"Europe/Paris\n"`, which glibc does not recognise (falls back to UTC). The file is now written without a
  trailing newline, like RetroArch's own timezone menu does.

## [0.10.0] - 2026-12-12 - 23:55
### Added
- `config/uEnv-*.txt` variants: `auto` (`EDID:1024x768p60`), `tv` (720p60), 1024x768, 1280x1024, 1360x768,
  1366x768, 1680x1050 — only modes present in the 3.4 kernel's tables. `flash-sd.sh` and `release.sh` copy them
  next to `uEnv.txt` on the FAT partition.
- `examples/asound-jack.conf`: analog jack output (`sunxicodec`) via `/storage/.config/asound.conf`.
- Demo mode test mode (`attract.test`): one attempt per boot, launch methods A/B/C, per-method verbose logs,
  winner saved in `attract.winner`; `attract-safe.cfg`.
### Fixed
- Demo mode started right after boot: idle time is now measured with `/proc/uptime` (immune to the
  `fakeclock.sh` clock jump) and activity is stored as a timestamp instead of a file mtime.
- Failure counter was reset by players that quit after a few seconds: a stop under 10 s is now a failure,
  3 consecutive failures disable the demo, and attempts are at least 10 min apart.
- RetroArch's own screensaver no longer kicks in before the demo while the demo is enabled.
### Notes
- 1440x900 is not in any kernel mode table: such monitors get their native mode through EDID only.

## [0.9.0] - 2026-12-12 - 22:30
### Added
- Experimental demo ("attract") mode: `storage/.config/attract.sh` + `attract-retroarch.cfg`.
  After 180 s idle in the menu (no game loaded, no gamepad input) it plays random
  `/storage/videos/*/*.mp4` with RetroArch's built-in FFmpeg player; any input returns to the menu.
- Opt-in: off by default, enable with `touch /storage/.config/attract.enabled` on the console.
- Safety: never runs during a game, disables itself after 3 failures, log capped at 200 KB.
- Changelog in Keep a Changelog format; README "Latest changes" section.
- Credits for the A20 build: mh287 (asdf288 on GitHub), with links to the libretro forum thread and releases.

## [0.8.0] - 2026-12-12 - 21:50
### Added
- 11 menu looks (`storage/themes/*.cfg`): nouvel-an (default), noel, neige, neige-animee, synthwave,
  noir, neon, crt, pixel, ocean, coucher-soleil.
- `storage/.config/theme.sh <name>` to switch look on the device.
- `scripts/make-wallpapers.py`: generates the 1280x720 wallpapers with ImageMagick (no third-party art).
### Notes
- XMB values checked against RetroArch v1.9.14: with a shader pipeline > 0 and a colour theme other than
  "wallpaper" (10), the wallpaper is not drawn, so wallpaper looks use pipeline 0.

## [0.7.0] - 2026-12-12 - 21:15
### Added
- Dated releases: `release.sh` (read-only snapshot, hardlinked to the previous one, `current` symlink),
  `rollback.sh`, and `deploy.sh` to push `current/` to a running M1 over SSH.
### Changed
- `flash-sd.sh` now flashes from `current/`.

## [0.6.0] - 2026-12-12 - 20:40
### Added
- Clock for an offline board without RTC battery: `fakeclock.sh` (restore at boot, save every 60 s),
  started in the background by `autostart.sh`; `storage/.cache/timezone`.

## [0.5.0] - 2026-12-12 - 20:05
### Added
- `scripts/make-playlists.py`: builds RetroArch 1.9 playlists from `storage/roms/<system>/` with the right core.
- `examples/` playlist with a fictional game.

## [0.4.0] - 2026-12-12 - 19:35
### Added
- `scripts/update-joypads.sh`: copies upstream RetroArch udev joypad profiles missing from the image
  into `storage/joypads/udev/` (about 100 extra pads with the 3.7 image).

## [0.3.0] - 2026-12-12 - 19:10
### Added
- `docs/cores.md`: recommended light cores per system for the A20.

## [0.2.0] - 2026-12-12 - 18:40
### Added
- `storage/.config/retroarch-overrides.cfg`: Start+Select menu combo, core aspect ratio (4:3 with
  black bars), overscan crop, smoothing, 60 Hz, simplified offline menu.
- `flash-sd.sh` builds `retroarch.cfg` from the image's default plus these overrides.

## [0.1.0] - 2026-12-12 - 18:05
### Added
- `config/uEnv.txt` forcing 1280x720p60 (fixes the black screen caused by 720p50 on many monitors).
- `flash-sd.sh`: SHA-256 check of the Lakka image, strict device checks, dd, md5 check of KERNEL/SYSTEM,
  data partition growth.
- README.

[0.12.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.11.2...v0.12.0
[0.11.2]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.11.1...v0.11.2
[0.11.1]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.11.0...v0.11.1
[0.11.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.10.1...v0.11.0
[0.10.1]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.10.0...v0.10.1
[0.10.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/Kianouch/bananapi-lakka-console/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/Kianouch/bananapi-lakka-console/releases/tag/v0.1.0
