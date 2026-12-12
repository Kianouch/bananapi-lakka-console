#!/bin/sh
# Mode démo vidéo (v3, expérimental) — busybox sh.
# Actif seulement si /storage/.config/attract.enabled existe (désactivé par défaut).
# Au menu (aucun jeu lancé) et sans activité manette depuis IDLE s : arrête RetroArch,
# enchaîne des vidéos /storage/videos/*/*.mp4 avec le lecteur FFmpeg intégré de RetroArch,
# et revient au menu à la moindre action sur une manette. Ne joue JAMAIS pendant une partie.
#
# MODE TEST (fichier /storage/.config/attract.test présent) :
#   - inactivité 60 s ;
#   - UNE seule tentative par démarrage, puis désactivation (attract.enabled -> attract.disabled) ;
#   - la tentative essaie les variantes de lancement A, B, C dans l'ordre ; la première qui
#     tient plus de WIN_SECS s est GAGNANTE (notée dans le log et dans attract.winner) ;
#   - journal --verbose de chaque variante : /storage/logs/attract-<A|B|C>.log
#   A = méthode v2 : retroarch --appendconfig=attract-retroarch.cfg <vidéo>
#   B = même contexte que retroarch.service : unité systemd transitoire, fichiers d'environnement
#       du service, config complète SANS appendconfig
#   C = comme A + attract-safe.cfg (sans son, sans vidéo threadée)
# Mode normal : utilise la variante notée dans attract.winner (A par défaut), 3 échecs consécutifs
# -> désactivation, au moins RETRY_GAP s entre deux tentatives.
# Pendant que la démo est activée, l'économiseur d'étoiles de RetroArch est repoussé à 600 s
# (menu_screensaver_timeout) pour ne pas passer avant elle ; remis à 120 s à la désactivation.

CONF=/storage/.config
ENABLED=$CONF/attract.enabled
TESTFLAG=$CONF/attract.test
WINNER=$CONF/attract.winner
APPEND=$CONF/attract-retroarch.cfg
SAFE=$CONF/attract-safe.cfg
RACFG=$CONF/retroarch/retroarch.cfg
LOG=/storage/logs/attract.log
ACT=/tmp/attract.activity
UNIT=attract-demo
VIDEO_SECS=${VIDEO_SECS:-35}
MIN_PLAY=${MIN_PLAY:-10}
WIN_SECS=${WIN_SECS:-20}
RETRY_GAP=${RETRY_GAP:-600}
BOOT_DELAY=${BOOT_DELAY:-60}
SAVER_DEMO=600
SAVER_NORMAL=120
FAILS=0
LAST_TRY=-100000
VAR=""

[ -f "$ENABLED" ] || exit 0
mkdir -p /storage/logs
if [ -f "$TESTFLAG" ]; then TEST=1; IDLE=${IDLE:-60}; else TEST=0; IDLE=${IDLE:-180}; fi

up() { cut -d. -f1 /proc/uptime; }

log() {
  if [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 204800 ]; then mv -f "$LOG" "$LOG.1"; fi
  echo "$(date '+%Y-%m-%d %H:%M:%S') [up $(up)s] $*" >> "$LOG"
}

set_saver() {  # $1 = secondes ; ne touche qu'à menu_screensaver_timeout
  [ -f "$RACFG" ] || return
  grep -q '^menu_screensaver_timeout = ' "$RACFG" || return
  sed -i "s/^menu_screensaver_timeout = .*/menu_screensaver_timeout = \"$1\"/" "$RACFG"
}

# --- Lancement / suivi / arrêt d'une variante -------------------------------------
DEMO_PID=""
start_variant() {  # $1 = A|B|C, $2 = vidéo
  vlog=/storage/logs/attract-$1.log
  echo "=== $(date '+%F %T') variante $1 : $2" >> "$vlog"
  case "$1" in
    A) /usr/bin/retroarch --verbose --appendconfig="$APPEND" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
    C) /usr/bin/retroarch --verbose --appendconfig="$APPEND|$SAFE" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
    B) systemctl reset-failed "$UNIT" >/dev/null 2>&1
       systemd-run --unit="$UNIT" --quiet /bin/sh -c '
         set -a
         [ -f /run/libreelec/retroarch.conf ] && . /run/libreelec/retroarch.conf
         [ -f /storage/.cache/services/retroarch.conf ] && . /storage/.cache/services/retroarch.conf
         HOME=/storage
         set +a
         cd /
         exec /usr/bin/retroarch --verbose "$1" >> "$2" 2>&1' attract "$2" "$vlog"
       DEMO_PID="" ;;
  esac
}
variant_alive() {
  if [ "$VAR" = B ]; then systemctl is-active --quiet "$UNIT"; else kill -0 "$DEMO_PID" 2>/dev/null; fi
}
stop_variant() {
  if [ "$VAR" = B ]; then
    systemctl stop "$UNIT" >/dev/null 2>&1; systemctl reset-failed "$UNIT" >/dev/null 2>&1
  elif [ -n "$DEMO_PID" ]; then
    kill "$DEMO_PID" 2>/dev/null; sleep 1; kill -9 "$DEMO_PID" 2>/dev/null
  fi
  DEMO_PID=""
}

restore() { stop_variant; systemctl start retroarch; }

disable_demo() {  # $1 = raison
  mv -f "$ENABLED" "$CONF/attract.disabled" 2>/dev/null
  set_saver "$SAVER_NORMAL"
  log "mode démo DÉSACTIVÉ ($1) : attract.enabled -> attract.disabled"
}
trap 'restore; exit 0' INT TERM

mark_activity() { up > "$ACT"; }
last_activity() { v=$(cat "$ACT" 2>/dev/null); case "$v" in ''|*[!0-9]*) echo 0 ;; *) echo "$v" ;; esac; }

WATCHED=" "
watch_inputs() {
  for dev in /dev/input/event*; do
    [ -e "$dev" ] || continue
    case "$WATCHED" in *" $dev "*) continue ;; esac
    WATCHED="$WATCHED$dev "
    ( while head -c 24 "$dev" > /dev/null 2>&1; do cut -d. -f1 /proc/uptime > "$ACT"; done ) &
    log "surveillance de $dev"
  done
}

main_pid() { pidof retroarch | awk '{print $1}'; }
in_game() {
  p=$(main_pid); [ -n "$p" ] || return 1
  grep -q '_libretro\.so' "/proc/$p/maps" 2>/dev/null
}

random_video() {
  n=$(ls /storage/videos/*/*.mp4 2>/dev/null | wc -l)
  [ "$n" -gt 0 ] || return 1
  i=$(( $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % n + 1 ))
  ls /storage/videos/*/*.mp4 | sed -n "${i}p"
}

# Joue UNE vidéo avec la variante $VAR. Code retour :
#   0 = a joué au moins MIN_PLAY s (fin normale ou coupée à VIDEO_SECS)
#   1 = s'est arrêtée trop tôt (échec)   2 = activité manette (retour au menu demandé)
# PLAYED = durée de lecture observée.
play_one() {
  v=$1; start_variant "$VAR" "$v"; t0=$(up); PLAYED=0
  while :; do
    sleep 1
    PLAYED=$(( $(up) - t0 ))
    [ "$(last_activity)" -gt "$DEMO_START" ] && return 2
    if ! variant_alive; then
      DEMO_PID=""
      [ "$PLAYED" -lt "$MIN_PLAY" ] && return 1
      return 0
    fi
    [ "$PLAYED" -ge "$VIDEO_SECS" ] && { stop_variant; return 0; }
  done
}

begin_demo() {
  LAST_TRY=$(up)
  log "démo : arrêt de RetroArch"
  systemctl stop retroarch
  sleep 1
  [ -f /run/libreelec/retroarch.conf ] && . /run/libreelec/retroarch.conf
  export HOME=/storage ALSA_CARD LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-/usr/lib:/tmp/cores}"
  DEMO_START=$(up)
}

# --- Tentative en mode test : A puis B puis C ---------------------------------------
test_attempt() {
  begin_demo
  found=""
  for VAR in A B C; do
    v=$(random_video) || { log "TEST : aucune vidéo dans /storage/videos"; break; }
    log "TEST variante $VAR : $v"
    play_one "$v"; rc=$?
    if [ $rc -eq 2 ]; then log "TEST interrompu par la manette pendant $VAR (${PLAYED}s)"; stop_variant; break; fi
    if [ "$PLAYED" -ge "$WIN_SECS" ] || { [ $rc -eq 0 ] && [ "$PLAYED" -ge "$WIN_SECS" ]; }; then
      found=$VAR; log "TEST variante $VAR GAGNANTE (${PLAYED}s)"; echo "$VAR" > "$WINNER"; break
    fi
    log "TEST variante $VAR : échec, arrêt après ${PLAYED}s (voir /storage/logs/attract-$VAR.log)"
    stop_variant
    VAR=""
  done
  [ -z "$found" ] && log "TEST : aucune variante n'a tenu ${WIN_SECS}s"
  disable_demo "mode test : une seule tentative par démarrage"   # avant restore : RetroArch relit le cfg
  restore
}

# --- Démo normale avec la variante gagnante ------------------------------------------
normal_demo() {
  VAR=$(cat "$WINNER" 2>/dev/null); case "$VAR" in A|B|C) ;; *) VAR=A ;; esac
  begin_demo
  while :; do
    v=$(random_video) || { log "aucune vidéo dans /storage/videos"; restore; return; }
    log "vidéo ($VAR) : $v"
    play_one "$v"; rc=$?
    case $rc in
      2) log "activité manette : retour au menu"; restore; return ;;
      1) FAILS=$((FAILS + 1)); log "ECHEC $FAILS/3 : arrêt après ${PLAYED}s ($v)"
         [ "$FAILS" -ge 3 ] && { disable_demo "3 échecs consécutifs"; restore; exit 1; }
         restore
         return ;;
      0) FAILS=0 ;;
    esac
  done
}

# --- Boucle principale -----------------------------------------------------------
set_saver "$SAVER_DEMO"
log "démarrage v3 (test=$TEST, attente ${BOOT_DELAY}s, inactivité ${IDLE}s, ${RETRY_GAP}s entre tentatives)"
sleep "$BOOT_DELAY"
mark_activity
last_scan=-1000
while [ -f "$ENABLED" ]; do
  if [ $(( $(up) - last_scan )) -ge 60 ]; then watch_inputs; last_scan=$(up); fi
  sleep 5
  [ $(( $(up) - $(last_activity) )) -ge "$IDLE" ] || continue
  [ $(( $(up) - LAST_TRY )) -ge "$RETRY_GAP" ] || continue
  if [ -z "$(main_pid)" ]; then mark_activity; continue; fi
  if in_game; then mark_activity; continue; fi
  if [ "$TEST" = 1 ]; then test_attempt; exit 0; fi
  normal_demo
  mark_activity
done
log "attract.enabled absent : arrêt"
