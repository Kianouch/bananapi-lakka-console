#!/bin/sh
# Mode démo vidéo (v1, non testé sur M1) — busybox sh.
# Actif seulement si /storage/.config/attract.enabled existe.
# Au menu (aucun jeu lancé) et sans activité manette depuis IDLE s : arrête RetroArch,
# enchaîne des vidéos /storage/videos/*/*.mp4 avec le lecteur FFmpeg intégré de RetroArch,
# et revient au menu à la moindre action sur une manette.
# Ne joue JAMAIS pendant une partie. Se désactive tout seul après 3 échecs.

CONF=/storage/.config
ENABLED=$CONF/attract.enabled
APPEND=$CONF/attract-retroarch.cfg
LOG=/storage/logs/attract.log
ACT=/tmp/attract.activity
IDLE=${IDLE:-180}          # secondes d'inactivité avant la démo
VIDEO_SECS=${VIDEO_SECS:-35} # durée max par vidéo
BOOT_DELAY=${BOOT_DELAY:-60}
FAILS=0
DEMO_PID=""

[ -f "$ENABLED" ] || exit 0
mkdir -p /storage/logs

log() {
  if [ -f "$LOG" ] && [ "$(stat -c %s "$LOG" 2>/dev/null || echo 0)" -gt 204800 ]; then
    mv -f "$LOG" "$LOG.1"
  fi
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"
}

fail() {
  FAILS=$((FAILS + 1))
  log "ECHEC $FAILS/3 : $*"
  if [ "$FAILS" -ge 3 ]; then
    mv -f "$ENABLED" "$CONF/attract.disabled" 2>/dev/null
    log "3 échecs : mode démo DÉSACTIVÉ (attract.enabled -> attract.disabled)"
    restore
    exit 1
  fi
}

restore() {
  if [ -n "$DEMO_PID" ]; then
    kill "$DEMO_PID" 2>/dev/null; sleep 1; kill -9 "$DEMO_PID" 2>/dev/null
    DEMO_PID=""
  fi
  systemctl start retroarch
}
trap 'restore; exit 0' INT TERM

now() { date +%s; }
mtime() { stat -c %Y "$1" 2>/dev/null || echo 0; }

# --- Détection d'activité : un lecteur par /dev/input/event* -------------------
WATCHED=" "
watch_inputs() {
  for dev in /dev/input/event*; do
    [ -e "$dev" ] || continue
    case "$WATCHED" in *" $dev "*) continue ;; esac
    WATCHED="$WATCHED$dev "
    (
      while head -c 24 "$dev" > /dev/null 2>&1; do
        touch "$ACT"
      done
    ) &
    log "surveillance de $dev"
  done
}

# --- Un jeu tourne-t-il ? (un coeur libretro est chargé dans RetroArch) ----------
main_pid() { pidof retroarch | awk '{print $1}'; }
in_game() {
  p=$(main_pid)
  [ -n "$p" ] || return 1
  grep -q '_libretro\.so' "/proc/$p/maps" 2>/dev/null
}

random_video() {
  n=$(ls /storage/videos/*/*.mp4 2>/dev/null | wc -l)
  [ "$n" -gt 0 ] || return 1
  i=$(( $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % n + 1 ))
  ls /storage/videos/*/*.mp4 | sed -n "${i}p"
}

run_demo() {
  log "démo : arrêt de RetroArch"
  systemctl stop retroarch
  sleep 1
  [ -f /run/libreelec/retroarch.conf ] && . /run/libreelec/retroarch.conf
  export HOME=/storage ALSA_CARD LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-/usr/lib:/tmp/cores}"
  start=$(now)
  while :; do
    v=$(random_video) || { fail "aucune vidéo dans /storage/videos"; restore; return; }
    log "vidéo : $v"
    /usr/bin/retroarch --appendconfig="$APPEND" "$v" >/dev/null 2>&1 &
    DEMO_PID=$!
    t0=$(now)
    while :; do
      sleep 1
      if [ "$(mtime "$ACT")" -gt "$start" ]; then
        log "activité manette : retour au menu"
        restore
        return
      fi
      if ! kill -0 "$DEMO_PID" 2>/dev/null; then
        if [ $(( $(now) - t0 )) -lt 4 ]; then
          DEMO_PID=""
          fail "le lecteur s'est arrêté immédiatement ($v)"
          restore
          return
        fi
        break   # fin de vidéo normale : suivante
      fi
      if [ $(( $(now) - t0 )) -ge "$VIDEO_SECS" ]; then
        kill "$DEMO_PID" 2>/dev/null; sleep 1; kill -9 "$DEMO_PID" 2>/dev/null
        break
      fi
    done
    DEMO_PID=""
    FAILS=0
  done
}

# --- Boucle principale -----------------------------------------------------------
log "démarrage (attente ${BOOT_DELAY}s, inactivité ${IDLE}s)"
sleep "$BOOT_DELAY"
touch "$ACT"
last_scan=0
while [ -f "$ENABLED" ]; do
  if [ $(( $(now) - last_scan )) -ge 60 ]; then watch_inputs; last_scan=$(now); fi
  sleep 5
  idle=$(( $(now) - $(mtime "$ACT") ))
  [ "$idle" -ge "$IDLE" ] || continue
  if [ -z "$(main_pid)" ]; then
    fail "RetroArch introuvable"
    sleep 30; continue
  fi
  if in_game; then touch "$ACT"; continue; fi
  run_demo
  touch "$ACT"
done
log "attract.enabled absent : arrêt"
