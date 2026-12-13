#!/bin/sh
# Run ON THE CONSOLE (busybox sh, over SSH). Makes /storage/bin/retroarch-demo: a copy of /usr/bin/retroarch
# with one byte changed, which fixes the built-in video player freezing after ~3 frames on 32-bit ARM.
# /usr/bin/retroarch itself is never modified (it lives on the read-only system image).
#
# The bug (RetroArch 1.9.14, cores/libretro-ffmpeg/video_buffer.c, video_buffer_return_open_slot):
#     video_buffer->head--;
#     video_buffer->head %= video_buffer->capacity;
# head is int64_t, capacity is size_t. On 32-bit ARM size_t is 32 bits, so the modulo is SIGNED:
# -1 % 4 == -1, head becomes -1, the decoder never finds a free slot again, retro_run waits forever.
# On 64-bit PCs the modulo is unsigned and (2^64-1) % 4 == 3 happens to be right.
# The patch turns `bl __aeabi_ldivmod` into `bl __aeabi_uldivmod` at that single call site
# (same calling convention; head-1 is then reduced as unsigned, which gives the right slot).
#
# Only for the exact binary of the Lakka A20 3.7 community build (Banana Pi, 2021-12-29), checked by SHA-256.
set -u
SRC=/usr/bin/retroarch
DST=/storage/bin/retroarch-demo
SRC_SHA=87ac3dd767873bb8bc18092d4aba4e061bca36198343ad1eae2e171c30c55af8
DST_SHA=4a49eb346c22d79549c7f10ccffb53adc1c99f05077f37011744fb25b6185823
OFF=2567140   # 0x272be4 = vaddr 0x27abe4 - 0x8000 ; byte 0x1a -> 0x0b

sha() { sha256sum "$1" | cut -d' ' -f1; }

[ "$(sha "$SRC")" = "$SRC_SHA" ] || { echo "Unexpected $SRC (not the Lakka A20 3.7 build this patch is for). Nothing done." >&2; exit 1; }
if [ -f "$DST" ] && [ "$(sha "$DST")" = "$DST_SHA" ]; then echo "Already patched: $DST"; exit 0; fi
mkdir -p "$(dirname "$DST")"
cp -f "$SRC" "$DST.tmp" || exit 1
printf '\013' | dd of="$DST.tmp" bs=1 seek="$OFF" count=1 conv=notrunc 2>/dev/null
if [ "$(sha "$DST.tmp")" != "$DST_SHA" ]; then rm -f "$DST.tmp"; echo "Patch check failed, nothing installed." >&2; exit 1; fi
chmod 755 "$DST.tmp" && mv -f "$DST.tmp" "$DST" && sync
echo "OK: $DST (used only by attract.sh for the demo videos)"
