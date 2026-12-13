#!/bin/bash
# Run on your PC (needs ffmpeg with libx264 + libmp3lame).
# Converts storage/videos/<system>/*.mp4 into light clips the A20 plays smoothly:
# storage/videos-lite/<system>/*.mp4 = H.264 Constrained Baseline 240p 30 fps + MP3 44.1 kHz stereo.
# Originals are left untouched. Usage: scripts/convert-videos.sh [storage dir]   (default: ./storage)
set -u
cd "${1:-storage}" || exit 1
n=0; fail=0
for f in videos/*/*.mp4; do
  [ -e "$f" ] || continue
  out="videos-lite/${f#videos/}"; mkdir -p "$(dirname "$out")"
  [ -s "$out" ] && continue
  if nice -n 15 ffmpeg -nostdin -hide_banner -loglevel error -y -i "$f" \
    -vf "scale=-2:240:flags=bicubic,fps=30,format=yuv420p" \
    -c:v libx264 -profile:v baseline -level 3.0 -preset medium -crf 26 -maxrate 400k -bufsize 800k -g 60 \
    -c:a libmp3lame -ar 44100 -ac 2 -b:a 96k -movflags +faststart "$out.tmp.mp4" &&
    mv -f "$out.tmp.mp4" "$out"; then
    n=$((n+1))
  else
    fail=$((fail+1)); rm -f "$out.tmp.mp4"; echo "FAIL $f"
  fi
done
echo "converted=$n failed=$fail"
