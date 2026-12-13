#!/usr/bin/env bash
# Flash an SD card for the Banana Pi M1 (Allwinner A20) with Lakka + this project's config.
# Usage: ./flash-sd.sh /dev/sdX [--yes] [--max-gb N]
#   Content comes from ./current/ (create it with ./release.sh).
# Env:  BASE_DIR        project dir (default: this script's dir)
#       LAKKA_IMG       path to the Lakka .img.gz (default: $BASE_DIR/<name below>)
#       FORBIDDEN_DISKS space-separated disk names that must never be written (e.g. "sdX sdY")
set -euo pipefail

BASE="${BASE_DIR:-$(cd "$(dirname "$0")" && pwd)}"
IMG="${LAKKA_IMG:-$BASE/Lakka-A20.arm-3.7-devel-20211229175200-ae8ab62-bananapi.img.gz}"
IMG_SHA256=ccb94d329112d0e60c58193b00450e0650167c4e22a9f10a7b237e59bcd23861
FORBIDDEN_DISKS="${FORBIDDEN_DISKS:-}"
CURRENT="$BASE/current"
UENV="$CURRENT/boot/uEnv.txt"
STORAGE="$CURRENT/storage/"
OVERRIDES="$STORAGE/.config/retroarch-overrides.cfg"
MNT="$BASE/mnt"
MIN_GB=7
MAX_GB=130

DEV="" ; YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --max-gb) shift; MAX_GB="$1" ;;
    /dev/*) DEV="$1" ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done
[ -n "$DEV" ] || { echo "Usage: $0 /dev/sdX [--yes] [--max-gb N]" >&2; exit 2; }

mkdir -p "$BASE/logs" "$MNT/boot" "$MNT/storage" "$MNT/system"
LOG="$BASE/logs/flash-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG") 2>&1
die() { echo "ERROR: $*" >&2; exit 1; }
step() { echo; echo "=== $* ==="; }

# --- Safety checks (nothing is written before all of them pass) ---------------
{ [ -d "$CURRENT/storage" ] && [ -f "$UENV" ]; } || die "no current release ($CURRENT): run ./release.sh first"
[ -f "$IMG" ] || die "Lakka image not found: $IMG"
[ -b "$DEV" ] || die "$DEV is not a block device"
NAME=$(basename "$DEV")
[ "$(lsblk -dno TYPE "$DEV")" = disk ] || die "$DEV is not a whole disk"
for f in $FORBIDDEN_DISKS; do [ "$NAME" = "$f" ] && die "$DEV is in FORBIDDEN_DISKS"; done
case "$NAME" in md*|loop*|dm-*|nvme*|zram*) die "$DEV: this kind of device is never flashed" ;; esac
[ "$(lsblk -dno TRAN "$DEV" | tr -d ' ')" = usb ] || die "$DEV is not a USB device"
[ "$(cat "/sys/block/$NAME/removable")" = 1 ] || die "$DEV is not removable media"
SIZE=$(blockdev --getsize64 "$DEV")
[ "$SIZE" -ge $((MIN_GB*1000000000)) ] || die "size $SIZE < ${MIN_GB} GB"
[ "$SIZE" -le $((MAX_GB*1000000000)) ] || die "size $SIZE > ${MAX_GB} GB (use --max-gb if intended)"
while read -r part mp; do
  [ -z "$mp" ] && continue
  case "$mp" in "$MNT"/*) ;; *) die "$part is mounted on $mp" ;; esac
done < <(lsblk -rno PATH,MOUNTPOINT "$DEV" | tail -n +2)
[ "$(cat "/sys/block/$NAME/ro")" = 0 ] || die "$DEV is read-only"
if command -v sg_modes >/dev/null && sg_modes -6 "$DEV" 2>/dev/null | grep -q 'WP=1'; then
  die "$DEV is write-protected (hardware lock)"
fi

step "Target"
echo "Release: $(readlink "$CURRENT")"
lsblk -o NAME,SIZE,FSTYPE,LABEL,MODEL,TRAN,RO,MOUNTPOINTS "$DEV"
echo "Exact size: $SIZE bytes — EVERYTHING ON IT WILL BE ERASED"
if [ $YES -ne 1 ]; then
  read -r -p "Type the device name ($NAME) to confirm: " ans
  [ "$ans" = "$NAME" ] || die "not confirmed"
fi

step "Image SHA-256"
echo "$IMG_SHA256  $IMG" | sha256sum -c -

step "Unmount partitions of $DEV"
for p in $(lsblk -rno PATH "$DEV" | tail -n +2); do umount "$p" 2>/dev/null || true; done

step "Write image (dd)"
gunzip -c "$IMG" | dd of="$DEV" bs=4M conv=fsync status=progress
sync
partprobe "$DEV"; udevadm settle; sleep 2
P1="${DEV}1"; P2="${DEV}2"
[ "$(blkid -s LABEL -o value "$P1")" = LAKKA ] || die "partition 1 is not labelled LAKKA"

step "Check KERNEL/SYSTEM md5"
mount -o ro "$P1" "$MNT/boot"
( cd "$MNT/boot" && for f in KERNEL SYSTEM; do
    exp=$(awk '{print $1}' "$f.md5"); got=$(md5sum "$f" | awk '{print $1}')
    echo "$f expected=$exp got=$got"; [ "$exp" = "$got" ] || exit 1
  done ) || { umount "$MNT/boot"; die "md5 mismatch"; }

step "Build retroarch.cfg = Lakka default + overrides"
CFG=$(mktemp)
mount -t squashfs -o loop,ro "$MNT/boot/SYSTEM" "$MNT/system"
cp "$MNT/system/etc/retroarch.cfg" "$CFG"
umount "$MNT/system"; umount "$MNT/boot"
if [ -f "$OVERRIDES" ]; then
  grep -vE '^[[:space:]]*(#|$)' "$OVERRIDES" | while IFS= read -r line; do
    key=$(printf '%s' "$line" | sed 's/[[:space:]]*=.*//')
    if grep -q "^[[:space:]]*${key}[[:space:]]*=" "$CFG"; then
      awk -v k="$key" -v l="$line" '$0 ~ "^[[:space:]]*" k "[[:space:]]*=" { if (!d) { print l; d=1 }; next } { print }' "$CFG" > "$CFG.2" && mv "$CFG.2" "$CFG"
    else
      printf '%s\n' "$line" >> "$CFG"
    fi
  done
fi

step "Grow partition 2"
parted -s "$DEV" resizepart 2 100%
partprobe "$DEV"; udevadm settle; sleep 1
e2fsck -f -y "$P2" || [ $? -le 1 ]
resize2fs "$P2"

step "uEnv.txt + uEnv-*.txt variants"
mount "$P1" "$MNT/boot"
cp "$UENV" "$MNT/boot/uEnv.txt"
cp "$(dirname "$UENV")"/uEnv-*.txt "$MNT/boot/" 2>/dev/null || true
cat "$MNT/boot/uEnv.txt"
sync; umount "$MNT/boot"

step "Copy storage/"
mount "$P2" "$MNT/storage"
rsync -rlt --chmod=Du+w,Fu+w --info=stats1 "$STORAGE" "$MNT/storage/"
mkdir -p "$MNT/storage/.config/retroarch"
cp "$CFG" "$MNT/storage/.config/retroarch/retroarch.cfg"; rm -f "$CFG"
[ -f "$MNT/storage/.cache/fakeclock" ] || date +%s > "$MNT/storage/.cache/fakeclock"
du -sh "$MNT/storage"
df -h "$MNT/storage"
sync; umount "$MNT/storage"
sync

step "Done"
lsblk -o NAME,SIZE,FSTYPE,LABEL "$DEV"
echo "Log: $LOG"
