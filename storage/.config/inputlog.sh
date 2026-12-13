#!/bin/sh
# inputlog.sh — input diagnostics (busybox sh). Started in the background by autostart.sh.
# For 10 minutes after boot, every 15 s, writes to /storage/logs/input.log whatever changed in:
# USB devices (vendor:product + name), input devices (/proc/bus/input/devices), the kernel log (usb/hid/input),
# RetroArch's autoconfig messages. Also logs the FIRST event seen on each input device ("it sends something").
# Read only, never touches the input devices beyond reading them. Delete this file to turn it off.

LOG=/storage/logs/input.log
T=/tmp/inputlog
DURATION=${DURATION:-600}
STEP=${STEP:-15}
mkdir -p /storage/logs "$T"
[ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 204800 ] && mv -f "$LOG" "$LOG.1"

up() { read -r u _ < /proc/uptime; echo "${u%%.*}"; }
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') [up $(up)s] $*" >> "$LOG"; }

rd() { v=; { read -r v < "$1"; } 2>/dev/null; }   # builtin read, no fork
usb_list() {
  for d in /sys/bus/usb/devices/*; do
    [ -f "$d/idVendor" ] || continue
    rd "$d/idVendor"; vid=$v; rd "$d/idProduct"; prod=$v; rd "$d/manufacturer"; man=$v; rd "$d/product"
    echo "$vid:$prod $man $v [${d##*/}]"
  done
}

CHANGED=0
snap() {  # $1 = name, rest = command; logs the new state only if it changed (sets CHANGED=1)
  name=$1; shift
  "$@" > "$T/$name.new" 2>&1
  if ! cmp -s "$T/$name.new" "$T/$name"; then
    log "--- $name:"; cat "$T/$name.new" >> "$LOG"; mv -f "$T/$name.new" "$T/$name"; CHANGED=1
  fi
}

kernel() { dmesg 2>/dev/null | grep -i -E 'usb|hid|input|joystick|gamepad' | tail -n 40; }
ra() { command -v journalctl > /dev/null && journalctl -b -u retroarch --no-pager 2>/dev/null |
  grep -i -E 'autoconf|joypad|device|udev|not configured' | tail -n 30; }

first_event() {  # one-shot reader per input device
  for dev in /dev/input/event*; do
    [ -e "$dev" ] || continue
    n=${dev##*/}
    [ -f "$T/seen.$n" ] && continue
    : > "$T/seen.$n"
    rd "/sys/class/input/$n/device/name"; nm=$v
    ( [ "$(head -c 16 "$dev" 2>/dev/null | wc -c)" -gt 0 ] && log "first event from $dev ($nm)" ) &
  done
}

log "=== start (Lakka $(cat /etc/release 2>/dev/null), kernel $(uname -r))"
t0=$(up); round=0; extra=0
while [ $(( $(up) - t0 )) -lt "$DURATION" ]; do
  CHANGED=0
  snap usb usb_list
  snap inputs cat /proc/bus/input/devices
  [ "$CHANGED" = 1 ] && extra=2
  # kernel log, lsusb and RetroArch's journal cost more: every 4th round, and for 2 rounds after any change
  # (RetroArch logs its autoconfig a few seconds after a hotplug)
  if [ $((round % 4)) = 0 ] || [ "$extra" -gt 0 ]; then
    command -v lsusb > /dev/null && snap lsusb lsusb
    snap kernel kernel
    snap retroarch ra
    [ "$extra" -gt 0 ] && extra=$((extra - 1))
  fi
  first_event
  round=$((round + 1))
  sleep "$STEP"
done
snap kernel kernel
snap retroarch ra
log "=== end (${DURATION}s)"
