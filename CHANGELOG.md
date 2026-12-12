# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

<!-- release.sh adds local release entries right below this line -->

## [0.10.1] - 2026-12-13
### Fixed
- Wrong date/time in the RetroArch menu (UTC shown instead of local time): RetroArch 1.9.14 reads
  `/storage/.cache/timezone` with `filestream_gets()` and keeps the trailing newline, so `TZ` became
  `"Europe/Paris\n"`, which glibc does not recognise (falls back to UTC). The file is now written without a
  trailing newline, like RetroArch's own timezone menu does.

## [0.10.0] - 2026-12-12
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

## [0.9.0] - 2026-12-12
### Added
- Experimental demo ("attract") mode: `storage/.config/attract.sh` + `attract-retroarch.cfg`.
  After 180 s idle in the menu (no game loaded, no gamepad input) it plays random
  `/storage/videos/*/*.mp4` with RetroArch's built-in FFmpeg player; any input returns to the menu.
- Opt-in: off by default, enable with `touch /storage/.config/attract.enabled` on the console.
- Safety: never runs during a game, disables itself after 3 failures, log capped at 200 KB.
- Changelog in Keep a Changelog format; README "Latest changes" section.
- Credits for the A20 build: mh287 (asdf288 on GitHub), with links to the libretro forum thread and releases.

## [0.8.0] - 2026-12-12
### Added
- 11 menu looks (`storage/themes/*.cfg`): nouvel-an (default), noel, neige, neige-animee, synthwave,
  noir, neon, crt, pixel, ocean, coucher-soleil.
- `storage/.config/theme.sh <name>` to switch look on the device.
- `scripts/make-wallpapers.py`: generates the 1280x720 wallpapers with ImageMagick (no third-party art).
### Notes
- XMB values checked against RetroArch v1.9.14: with a shader pipeline > 0 and a colour theme other than
  "wallpaper" (10), the wallpaper is not drawn, so wallpaper looks use pipeline 0.

## [0.7.0] - 2026-12-12
### Added
- Dated releases: `release.sh` (read-only snapshot, hardlinked to the previous one, `current` symlink),
  `rollback.sh`, and `deploy.sh` to push `current/` to a running M1 over SSH.
### Changed
- `flash-sd.sh` now flashes from `current/`.

## [0.6.0] - 2026-12-12
### Added
- Clock for an offline board without RTC battery: `fakeclock.sh` (restore at boot, save every 60 s),
  started in the background by `autostart.sh`; `storage/.cache/timezone`.

## [0.5.0] - 2026-12-12
### Added
- `scripts/make-playlists.py`: builds RetroArch 1.9 playlists from `storage/roms/<system>/` with the right core.
- `examples/` playlist with a fictional game.

## [0.4.0] - 2026-12-12
### Added
- `scripts/update-joypads.sh`: copies upstream RetroArch udev joypad profiles missing from the image
  into `storage/joypads/udev/` (about 100 extra pads with the 3.7 image).

## [0.3.0] - 2026-12-12
### Added
- `docs/cores.md`: recommended light cores per system for the A20.

## [0.2.0] - 2026-12-12
### Added
- `storage/.config/retroarch-overrides.cfg`: Start+Select menu combo, core aspect ratio (4:3 with
  black bars), overscan crop, smoothing, 60 Hz, simplified offline menu.
- `flash-sd.sh` builds `retroarch.cfg` from the image's default plus these overrides.

## [0.1.0] - 2026-12-12
### Added
- `config/uEnv.txt` forcing 1280x720p60 (fixes the black screen caused by 720p50 on many monitors).
- `flash-sd.sh`: SHA-256 check of the Lakka image, strict device checks, dd, md5 check of KERNEL/SYSTEM,
  data partition growth.
- README.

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
