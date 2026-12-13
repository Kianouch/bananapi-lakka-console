#!/bin/sh
# attract.sh — demo mode for Lakka on the Banana Pi M1 (busybox sh). Started in the background by autostart.sh.
#
# Opt-in: does nothing unless /storage/.config/attract.enabled exists.
# In the menu (no game loaded), after IDLE s without any input: stops RetroArch and plays random clips of
# /storage/videos-lite/*/*.mp4 full screen with sound; any key/button of any input device (even
# an unconfigured gamepad or a keyboard), or plugging one in, brings the menu back. Never during a game.
#
# How the clips are played (each point fixes something seen on the real board):
# - /storage/bin/retroarch-demo (see scripts/patch-retroarch-demo.sh): RetroArch 1.9.14 with a one-byte fix of the
#   built-in video player, which freezes after ~3 frames on 32-bit ARM. Used only here, checked by SHA-256;
#   falls back to /usr/bin/retroarch if missing. Menu and games always use the stock binary.
# - attract-swrender.cfg: forces the player's software path (its GL path crashes on the Mali-400).
# - attract-retroarch.cfg: no config saving, no dummy core at the end of a clip (no bare menu between clips).
# - each clip is cut at CLIP_SECS (clips last 28-30 s); RetroArch's own screensaver is pushed to SAVER_ON s
#   while the demo is enabled, so the stars never come first.
# - a clip that stops before MIN_PLAY s, writes "deadlock" in its log or stops using the CPU is a failure;
#   3 failures in a row switch to a slideshow of /storage/thumbnails/*/Named_Snaps/*.png (attract-image.cfg);
#   3 failures of the slideshow disable the demo (attract.enabled -> attract.disabled).
# - the menu config is saved before the demo and restored before the menu comes back.
#
# Logs: /storage/logs/attract.log (events), attract-video.log / attract-slides.log (RetroArch --verbose).
# Tunables (environment): IDLE BOOT_DELAY RETRY_GAP CLIP_SECS SLIDE_SECS MIN_PLAY FREEZE_TICKS

CONF=/storage/.config
ENABLED=$CONF/attract.enabled
MODEFILE=$CONF/attract.mode            # "video" (default) or "slides"
APPEND=$CONF/attract-retroarch.cfg
SWR=$CONF/attract-swrender.cfg
IMG=$CONF/attract-image.cfg
RACFG=$CONF/retroarch/retroarch.cfg
RASAVE=/tmp/attract-retroarch.cfg.saved
LOG=/storage/logs/attract.log
ACT=/tmp/attract.activity
VIDEOS="/storage/videos-lite/*/*.mp4"
SLIDES="/storage/thumbnails/*/Named_Snaps/*.png"
DEMO_BIN=/storage/bin/retroarch-demo
DEMO_SHA=4a49eb346c22d79549c7f10ccffb53adc1c99f05077f37011744fb25b6185823

IDLE=${IDLE:-180}
BOOT_DELAY=${BOOT_DELAY:-60}
RETRY_GAP=${RETRY_GAP:-600}
CLIP_SECS=${CLIP_SECS:-26}
SLIDE_SECS=${SLIDE_SECS:-8}
MIN_PLAY=${MIN_PLAY:-10}
FREEZE_TICKS=${FREEZE_TICKS:-30}       # less than 0.3 s of CPU in 5 s = frozen
SAVER_ON=600
SAVER_OFF=120

[ -f "$ENABLED" ] || exit 0
mkdir -p /storage/logs

# RetroArch binary for the demo: the fixed copy if intact (via the loader if /storage is noexec)
pick_binary() {
  RABIN=/usr/bin/retroarch
  if [ -f "$DEMO_BIN" ] && [ "$(sha256sum "$DEMO_BIN" | cut -d' ' -f1)" = "$DEMO_SHA" ]; then
    if grep -q ' /storage .*noexec' /proc/mounts || [ ! -x "$DEMO_BIN" ]; then
      RABIN="/usr/lib/ld-linux-armhf.so.3 $DEMO_BIN"
    else
      RABIN=$DEMO_BIN
    fi
  fi
}

# Cheap helpers: shell builtins only (no fork), they run every second during the demo.
up() { read -r u _ < /proc/uptime; echo "${u%%.*}"; }
now() { read -r NOW _ < /proc/uptime; NOW=${NOW%%.*}; }          # sets NOW, no subshell
readv() { v=; { read -r v < "$1"; } 2>/dev/null; }                 # sets v = first line of $1 ('' if none)

log() {
  if [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 204800 ]; then mv -f "$LOG" "$LOG.1"; fi
  echo "$(date '+%Y-%m-%d %H:%M:%S') [up $(up)s] $*" >> "$LOG"
}

set_saver() {  # $1 = seconds; only touches menu_screensaver_timeout (config + saved copy)
  for f in "$RACFG" "$RASAVE"; do
    if [ ! -f "$f" ] || ! grep -q '^menu_screensaver_timeout = ' "$f"; then continue; fi
    sed -i "s/^menu_screensaver_timeout = .*/menu_screensaver_timeout = \"$1\"/" "$f"
  done
}

mode() { readv "$MODEFILE"; [ "$v" = slides ] && echo slides || echo video; }

# --- Input activity ---------------------------------------------------------------
mark_activity() { now; echo "$NOW" > "$ACT"; }
last_act() { readv "$ACT"; case "$v" in ''|*[!0-9]*) LAST_ACT=0 ;; *) LAST_ACT=$v ;; esac; }  # sets LAST_ACT

WDIR=/tmp/attract.watch                 # one file per input device: pid of its reader
NEWDEV=0
watch_inputs() {  # one reader per input device (keyboards, configured or not gamepads...); every event
                  # refreshes the activity timestamp. Re-run often: picks up devices plugged in later and
                  # devices unplugged and plugged back. NEWDEV=1 if a reader was started.
  NEWDEV=0
  for dev in /dev/input/event*; do
    [ -e "$dev" ] || continue
    n=${dev##*/}; readv "$WDIR/$n"
    if [ -n "$v" ] && kill -0 "$v" 2>/dev/null; then continue; fi
    # at most one timestamp per second per device: a gamepad can send hundreds of events per second during a
    # game, and the timestamp only needs 1 s resolution (events wait in the kernel buffer meanwhile)
    ( while [ "$(head -c 16 "$dev" 2>/dev/null | wc -c)" -gt 0 ]; do
        read -r u _ < /proc/uptime; echo "${u%%.*}" > "$ACT"; sleep 1
      done ) &
    echo $! > "$WDIR/$n"; NEWDEV=1
    log "watching $dev ($(cat "/sys/class/input/$n/device/name" 2>/dev/null))"
  done
}

main_pid() { pidof retroarch | awk '{print $1}'; }
in_game() { p=$(main_pid); [ -n "$p" ] && grep -q '_libretro\.so' "/proc/$p/maps" 2>/dev/null; }

# --- One clip / slide ----------------------------------------------------------------
DEMO_PID=""
# shellcheck disable=SC2012,SC2086  # $1 is a glob on purpose, file names have no newlines
random_item() {  # $1 = glob
  n=$(ls $1 2>/dev/null | wc -l)
  [ "$n" -gt 0 ] || return 1
  i=$(( $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % n + 1 ))
  ls $1 | sed -n "${i}p"
}

start_item() {  # $1 = file, $2 = verbose log
  echo "=== $(date '+%F %T') $(mode) : $1" >> "$2"
  if [ "$(mode)" = slides ]; then
    $RABIN --verbose --appendconfig="$APPEND|$IMG" "$1" >> "$2" 2>&1 &
  else
    $RABIN --verbose --appendconfig="$APPEND|$SWR" "$1" >> "$2" 2>&1 &
  fi
  DEMO_PID=$!
}

stop_item() {
  [ -n "$DEMO_PID" ] && { kill "$DEMO_PID" 2>/dev/null; sleep 1; kill -9 "$DEMO_PID" 2>/dev/null; }
  DEMO_PID=""
}

cpu_ticks() {  # sets TICKS = utime + stime of the player (fields 14 and 15 of /proc/PID/stat; comm has no spaces)
  TICKS=0
  [ -n "$DEMO_PID" ] && { read -r _ _ _ _ _ _ _ _ _ _ _ _ _ ut st _ < "/proc/$DEMO_PID/stat"; } 2>/dev/null &&
    TICKS=$((ut + st))
}

# Plays one item. Returns 0 = played (end or cut), 1 = failure, 2 = gamepad input. PLAYED = seconds.
play_one() {
  m=$(mode); vlog=/storage/logs/attract-$m.log; mark=/tmp/attract.logcheck
  if [ -f "$vlog" ] && [ "$(wc -c < "$vlog")" -gt 1048576 ]; then mv -f "$vlog" "$vlog.1"; fi
  b0=0; [ -f "$vlog" ] && b0=$(wc -c < "$vlog")
  secs=$CLIP_SECS; [ "$m" = slides ] && secs=$SLIDE_SECS
  start_item "$1" "$vlog"; now; t0=$NOW; PLAYED=0; c0=-1; nextc=10; : > "$mark"
  while :; do
    sleep 1
    now; PLAYED=$((NOW - t0))
    watch_inputs
    if [ "$NEWDEV" = 1 ]; then log "input device plugged in during the demo"; stop_item; return 2; fi
    last_act; if [ "$LAST_ACT" -gt "$DEMO_START" ]; then stop_item; return 2; fi
    # shellcheck disable=SC3013  # busybox ash has -nt
    if [ "$vlog" -nt "$mark" ]; then   # only read the log when RetroArch wrote to it
      : > "$mark"
      if tail -c +"$((b0 + 1))" "$vlog" 2>/dev/null | grep -qi 'deadlock'; then
        log "\"deadlock\" in the log after ${PLAYED}s (frozen picture)"; stop_item; return 1
      fi
    fi
    if ! kill -0 "$DEMO_PID" 2>/dev/null; then
      DEMO_PID=""
      [ "$PLAYED" -lt "$MIN_PLAY" ] && return 1
      return 0
    fi
    if [ "$m" = video ] && [ "$PLAYED" -ge "$nextc" ]; then
      cpu_ticks; c=$TICKS
      if [ "$c0" -ge 0 ] && [ $((c - c0)) -lt "$FREEZE_TICKS" ]; then
        log "almost no CPU ($((c - c0)) ticks) after ${PLAYED}s (frozen picture)"; stop_item; return 1
      fi
      c0=$c; nextc=$((PLAYED + 5))
    fi
    [ "$PLAYED" -ge "$secs" ] && { stop_item; return 0; }
  done
}

# --- Demo session --------------------------------------------------------------------
begin_demo() {
  now; LAST_TRY=$NOW
  log "demo: stopping RetroArch"
  systemctl stop retroarch
  sleep 1
  cp -f "$RACFG" "$RASAVE" 2>/dev/null   # RetroArch has just saved its config on exit
  # shellcheck disable=SC1091
  [ -f /run/libreelec/retroarch.conf ] && . /run/libreelec/retroarch.conf
  export HOME=/storage ALSA_CARD LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-/usr/lib:/tmp/cores}"
  now; DEMO_START=$NOW
}

restore() {
  stop_item
  [ -s "$RASAVE" ] && cp -f "$RASAVE" "$RACFG" && sync
  systemctl start retroarch
}

disable_demo() {  # $1 = reason
  mv -f "$ENABLED" "$CONF/attract.disabled" 2>/dev/null
  set_saver "$SAVER_OFF"
  log "demo DISABLED ($1): attract.enabled -> attract.disabled"
}
trap 'restore; exit 0' INT TERM

FAILS=0
run_demo() {
  begin_demo
  while :; do
    if [ "$(mode)" = slides ]; then g=$SLIDES; else g=$VIDEOS; fi
    item=$(random_item "$g") || { log "nothing to play ($g)"; restore; return; }
    log "$(mode): $item"
    play_one "$item"; rc=$?
    case $rc in
      2) log "input: back to the menu"; restore; return ;;
      1) FAILS=$((FAILS + 1)); log "FAILURE $FAILS/3 after ${PLAYED}s ($item)"
         if [ "$FAILS" -ge 3 ]; then
           if [ "$(mode)" = video ]; then
             log "3 failed clips in a row: switching to the slideshow"; echo slides > "$MODEFILE"; FAILS=0
           else
             disable_demo "3 consecutive failures"; restore; exit 1
           fi
         fi
         restore; return ;;
      0) FAILS=0 ;;
    esac
  done
}

# --- Main loop -----------------------------------------------------------------------
LAST_TRY=-100000
set_saver "$SAVER_ON"
sleep "$BOOT_DELAY"                     # nothing heavy before RetroArch is up
pick_binary
mkdir -p "$WDIR"
log "start (binary $RABIN, mode $(mode), boot delay ${BOOT_DELAY}s, idle ${IDLE}s, ${RETRY_GAP}s between demos)"
mark_activity
while [ -f "$ENABLED" ]; do
  watch_inputs
  sleep 5
  now; last_act
  [ $((NOW - LAST_ACT)) -ge "$IDLE" ] || continue
  [ $((NOW - LAST_TRY)) -ge "$RETRY_GAP" ] || continue
  if [ -z "$(main_pid)" ]; then mark_activity; continue; fi
  if in_game; then mark_activity; continue; fi
  run_demo
  mark_activity
done
log "attract.enabled missing: exiting"
