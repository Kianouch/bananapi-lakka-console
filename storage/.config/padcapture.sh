#!/bin/sh
# padcapture.sh — records the raw events of every gamepad for a few minutes, to build an exact profile offline
# (busybox sh). Runs only if /storage/.config/padcapture.enabled exists; started by autostart.sh.
#
# How to use: boot, wait for the menu, plug the pad in, then press slowly, once each:
#   Up, Down, Left, Right, A, B, X, Y, L, R, Select, Start
# For WINDOW s after boot, each joystick (even one plugged in later) gets a raw capture,
# /storage/logs/padcapture/eventN.bin (16-byte input_event records), plus eventN.txt (name, ids, capabilities).
# dd writes every event as it comes, so nothing is lost when the window closes. Capped at MAXEV events per connection.
# A pad that disconnects/reconnects (same eventN, new inputN) gets a new dd appending to the same .bin.

[ -f /storage/.config/padcapture.enabled ] || exit 0
OUT=/storage/logs/padcapture
WINDOW=${WINDOW:-1800}   # 30 min : dd attend sans rien coûter, les appuis peuvent venir tard
MAXEV=${MAXEV:-20000}
mkdir -p "$OUT"
for f in "$OUT"/*.bin "$OUT"/*.txt; do [ -f "$f" ] && mv -f "$f" "$f.prev"; done   # capture du boot précédent
: > /tmp/padcapture.pids
read -r t0 _ < /proc/uptime; t0=${t0%%.*}

while :; do
  read -r now _ < /proc/uptime; now=${now%%.*}
  [ $((now - t0)) -ge "$WINDOW" ] && break
  for e in /sys/class/input/event*; do
    set -- "$e"/device/js*
    [ -e "$1" ] || continue
    n=${e##*/}
    d=$e/device
    pid=; { read -r pid < "/tmp/padcapture.$n"; } 2>/dev/null
    [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && continue   # dd encore en lecture bloquante : rien à faire
    if [ -f "$OUT/$n.txt" ] && [ -f "/tmp/padcapture.seen.$n" ]; then
      # même eventN rebranché (l'adaptateur SFC se déconnecte toutes les ~4 s) : on continue la capture
      echo "reconnected at uptime ${now}s" >> "$OUT/$n.txt"
    else
      : > "/tmp/padcapture.seen.$n"
      {
        echo "name: $(cat "$d/name" 2>/dev/null)"
        echo "id: $(cat "$d/id/vendor" 2>/dev/null):$(cat "$d/id/product" 2>/dev/null) bus $(cat "$d/id/bustype" 2>/dev/null) version $(cat "$d/id/version" 2>/dev/null)"
        echo "key: $(cat "$d/capabilities/key" 2>/dev/null)"
        echo "abs: $(cat "$d/capabilities/abs" 2>/dev/null)"
        echo "seen at uptime ${now}s; arch $(uname -m)"
        for a in "$d"/js*; do [ -e "$a" ] && echo "js: ${a##*/}"; done
      } > "$OUT/$n.txt"
    fi
    # >> : les captures successives s'ajoutent (records de 16 octets, rien n'est écrasé)
    dd if="/dev/input/$n" bs=16 count="$MAXEV" 2>/dev/null >> "$OUT/$n.bin" &
    echo "$!" > "/tmp/padcapture.$n"; echo "$!" >> /tmp/padcapture.pids
  done
  sleep 5
done
# stop the captures (each dd has already written everything it read)
while read -r pid; do [ -n "$pid" ] && kill "$pid" 2>/dev/null; done < /tmp/padcapture.pids
sync
