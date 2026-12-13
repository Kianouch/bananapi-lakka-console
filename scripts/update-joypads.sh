#!/usr/bin/env bash
# Copy upstream RetroArch udev joypad profiles that are NOT already in the Lakka image
# into storage/joypads/udev/ (Lakka overlays /storage/joypads on top of its own profiles at boot).
# Useful for an offline console: newer pads work without the online updater.
# Usage: sudo scripts/update-joypads.sh            (needs root to mount the image read-only)
# Env:   BASE_DIR, LAKKA_IMG
set -euo pipefail

BASE="${BASE_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
IMG="${LAKKA_IMG:-$BASE/Lakka-A20.arm-3.7-devel-20211229175200-ae8ab62-bananapi.img.gz}"
REPO="$BASE/.cache/retroarch-joypad-autoconfig"
DEST="$BASE/storage/joypads/udev"
WORK=$(mktemp -d)
cleanup() {
  umount "$WORK/system" 2>/dev/null || true
  umount "$WORK/boot" 2>/dev/null || true
  [ -n "${LOOP:-}" ] && losetup -d "$LOOP" 2>/dev/null || true
  rm -rf "$WORK"
}
trap cleanup EXIT

[ -f "$IMG" ] || { echo "Lakka image not found: $IMG" >&2; exit 1; }

# 1. Upstream profiles
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  mkdir -p "$(dirname "$REPO")"
  git clone --depth 1 https://github.com/libretro/retroarch-joypad-autoconfig.git "$REPO"
fi

# 2. Profiles already shipped in the image (read-only mounts)
mkdir -p "$WORK/boot" "$WORK/system"
gunzip -c "$IMG" > "$WORK/lakka.img"
LOOP=$(losetup -r -P --find --show "$WORK/lakka.img")
mount -o ro "${LOOP}p1" "$WORK/boot"
mount -t squashfs -o loop,ro "$WORK/boot/SYSTEM" "$WORK/system"
ls "$WORK/system/etc/retroarch-joypad-autoconfig/udev" > "$WORK/in-image.txt"

# 3. Copy only what is missing (never overwrite)
mkdir -p "$DEST"
added=0
for f in "$REPO"/udev/*.cfg; do
  b=$(basename "$f")
  grep -qxF "$b" "$WORK/in-image.txt" && continue
  [ -e "$DEST/$b" ] && continue
  cp "$f" "$DEST/"
  added=$((added + 1))
done
echo "Profiles in image: $(wc -l < "$WORK/in-image.txt"), upstream: $(ls "$REPO"/udev/*.cfg | wc -l), added: $added"

# 4. Fixes for this board's kernel 3.4 (DS3/DS4/DualSense button order, DragonRise 0079:0011 = SNES layout);
#    same file names as the profiles they replace, so the /storage overlay hides the image's copy
cp "$BASE"/joypads-a20/udev/*.cfg "$DEST/"
echo "Kernel 3.4 overrides: $(ls "$BASE"/joypads-a20/udev/*.cfg | wc -l)"

# 5. Every other pad known to SDL_GameControllerDB (Linux entries, zlib licence), only for vendor:product ids
#    that still have no profile
DB="$BASE/.cache/gamecontrollerdb.txt"
curl -fsSL -o "$DB" https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/master/gamecontrollerdb.txt
rm -f "$DEST"/sdl_*.cfg
python3 "$BASE/scripts/sdl2retroarch.py" "$DB" "$DEST" "$WORK/system/etc/retroarch-joypad-autoconfig/udev" "$DEST"
