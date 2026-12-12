# Recommended cores on the Banana Pi M1 (A20, Mali-400 GLES2)

All of these ship in the Lakka 3.7 A20 community image (`/tmp/cores/*_libretro.so`).

| System | Core | Notes |
|---|---|---|
| NES / Famicom | `fceumm` | full speed, light |
| SNES / Super Famicom | `snes9x2005` | best speed/compatibility trade-off on the A20; avoid `snes9x` (current) and bsnes |
| Mega Drive / Genesis | `picodrive` | ARM-optimised; also 32X / Mega-CD |
| Master System / Game Gear | `picodrive` | `genesis_plus_gx` also works but is heavier |
| Game Boy / Game Boy Color | `gambatte` | |
| Game Boy Advance | `gpsp` | ARM dynarec; runs without BIOS (HLE), real `gba_bios.bin` improves compatibility |
| PlayStation | `pcsx_rearmed` | NEON dynarec; HLE BIOS works, a real `scph*.bin` improves compatibility |
| Arcade | `fbneo` | use an FBNeo romset; `neogeo.zip` in the same folder for Neo-Geo games |
| Intellivision | `freeintv` | needs `exec.bin` + `grom.bin` in `/storage/system/`; many games use the keypad (on-screen overlay) |

Not recommended on this board: N64, Dreamcast/Naomi/Atomiswave, PSP, Saturn, and recent MAME versions.
