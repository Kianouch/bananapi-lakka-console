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

IDLE=${IDLE:-300}                      # 5 min sans toucher aux manettes (18/12 au soir : 2 min -> 5 min, la musique a le temps)
BOOT_DELAY=${BOOT_DELAY:-60}
RETRY_GAP=${RETRY_GAP:-600}
CLIP_SECS=${CLIP_SECS:-26}
SLIDE_SECS=${SLIDE_SECS:-8}
MIN_PLAY=${MIN_PLAY:-10}
FREEZE_TICKS=${FREEZE_TICKS:-30}       # less than 0.3 s of CPU in 5 s = frozen
SAVER_ON=0                             # 0 = économiseur de RetroArch coupé tant que la démo est active
SAVER_OFF=120
GAME_IDLE=${GAME_IDLE:-600}            # jeu en pause / sans personne depuis 10 min -> sauvegarde, on quitte, démo (18/12)
APP_IDLE=${APP_IDLE:-$IDLE}            # appli Cocktails (Lutro) : même délai que le menu, rien à sauvegarder (22/12)
STATES=/storage/savestates
RESUME_LIST=$CONF/attract-resume.list  # sauvegardes .state.auto créées par cette règle (une par ligne), reprises 1 seule fois
NOPARK=$CONF/attract-nopark.list       # jeux (nom du fichier sans extension) à ne jamais garer : pas de démo pendant ceux-là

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
    if [ -n "$PY" ]; then
      # vrais gestes seulement (bouton enfoncé, grand mouvement de croix) : le bruit des manettes 2,4 GHz est ignoré
      $PY "$CONF/attract-watch.py" "$dev" "$ACT" 2>/dev/null &
    else
      ( while [ "$(head -c 16 "$dev" 2>/dev/null | wc -c)" -gt 0 ]; do
          read -r u _ < /proc/uptime; echo "${u%%.*}" > "$ACT"; sleep 1
        done ) &
    fi
    echo $! > "$WDIR/$n"; NEWDEV=1
    log "watching $dev ($(cat "/sys/class/input/$n/device/name" 2>/dev/null))"
  done
}

main_pid() { pidof retroarch | awk '{print $1}'; }
core_mapped() { p=$(main_pid); [ -n "$p" ] && grep -q '_libretro\.so' "/proc/$p/maps" 2>/dev/null; }
# État demandé à RetroArch (commandes réseau, attract-status.py) : "CONTENTLESS", "PLAYING sys,nom,crc32=..", "PAUSED ..".
# Un cœur peut rester en mémoire après « Quitter le jeu » : /proc/PID/maps seul croyait alors un jeu toujours chargé.
ra_status() { ST=""; [ -n "$PY" ] && [ -f "$CONF/attract-status.py" ] && ST=$($PY "$CONF/attract-status.py" 2>/dev/null); }
in_game() {
  core_mapped || return 1                 # aucun cœur en mémoire : sûrement pas de jeu (et pas de python lancé)
  ra_status
  case "$ST" in
    PLAYING*|PAUSED*) return 0 ;;
    CONTENTLESS*) return 1 ;;
  esac
  return 0                                # pas de réponse : prudence, on fait comme si un jeu était chargé
}
st_name() {  # nom du contenu (fichier sans extension) tiré de $ST : "PLAYING sys,nom,crc32=xxx"
  n=${ST#* }; n=${n#*,}; echo "${n%,crc32=*}"
}
ra_cmd() {  # $1 = commande réseau RetroArch (UDP local)
  $PY -c "import socket,sys; socket.socket(socket.AF_INET,socket.SOCK_DGRAM).sendto(sys.argv[1].encode(),('127.0.0.1',55355))" "$1" 2>/dev/null
}

# --- Jeu abandonné : sauvegarde .state.auto, on quitte proprement, la démo peut partir ----------------------
# Au prochain lancement du MÊME jeu, RetroArch recharge tout seul la sauvegarde (savestate_auto_load = true),
# puis consume_resume la supprime : un jeu quitté normalement repart de zéro. La case 0 du joueur est préservée.
park_game() {
  [ -n "$PY" ] || { log "jeu abandonné mais pas de python : pas de sauvegarde, pas de démo"; return 1; }
  name=$(st_name)
  [ -n "$name" ] || { log "jeu abandonné mais nom illisible ($ST) : pas de démo"; return 1; }
  if [ -f "$NOPARK" ] && grep -qxF "$name" "$NOPARK"; then
    log "jeu abandonné « $name » mais exclu (attract-nopark.list) : pas de démo"; return 1
  fi
  mkdir -p "$STATES"
  slot0="$STATES/$name.state"; keep=/tmp/attract-slot0.keep; rm -f "$keep"
  [ -f "$slot0" ] && cp -f "$slot0" "$keep"
  : > /tmp/attract-park.t0; sleep 1
  log "jeu abandonné depuis ${GAME_IDLE}s : « $name » -> sauvegarde"
  # RetroArch ignore SAVE_STATE / CLOSE_CONTENT quand son menu est ouvert (menu rapide d'un jeu en pause), et GET_STATUS
  # ne dit pas si le menu est ouvert : 1er essai tel quel, sinon on ferme le menu (MENU_TOGGLE) et on réessaie.
  ok=0; menu_closed=0
  for try in 1 2; do
    if [ $try = 2 ]; then log "pas de sauvegarde en 8 s : le menu du jeu est sûrement ouvert, on le ferme"; ra_cmd MENU_TOGGLE; menu_closed=1; sleep 3; fi
    ra_cmd SAVE_STATE
    i=0
    while [ $i -lt 8 ]; do
      sleep 1; i=$((i + 1))
      if [ -n "$(find "$slot0" -newer /tmp/attract-park.t0 2>/dev/null)" ]; then sleep 2; ok=1; break; fi
    done
    [ "$ok" = 1 ] && break
  done
  if [ "$ok" != 1 ]; then
    [ "$menu_closed" = 1 ] && ra_cmd MENU_TOGGLE                 # on remet le menu comme on l'a trouvé
    log "sauvegarde de « $name » introuvable : on laisse le jeu tel quel, pas de démo"
    rm -f "$keep"; return 1
  fi
  mv -f "$slot0" "$STATES/$name.state.auto"
  if [ -f "$keep" ]; then mv -f "$keep" "$slot0"; fi       # la sauvegarde manuelle du joueur revient à sa place
  grep -qxF "$name" "$RESUME_LIST" 2>/dev/null || echo "$name" >> "$RESUME_LIST"
  sync
  log "« $name » sauvegardé ($STATES/$name.state.auto), fermeture du jeu"
  ra_cmd CLOSE_CONTENT
  i=0; while [ $i -lt 15 ]; do sleep 1; i=$((i + 1)); ra_status; case "$ST" in CONTENTLESS*) break ;; esac; done
  log "jeu fermé (${i}s, état : ${ST:-pas de réponse}) : SRAM et scores écrits"
  return 0
}

# Appli Cocktails (cœur Lutro) : « Core does not support save states », donc park_game échouait et la démo ne partait
# jamais. Rien à sauvegarder ici : l'appli écrit elle-même bar.txt 2 s après chaque coche. On la ferme et c'est tout.
is_app() { case "$ST" in "PLAYING "[Ll]utro,*|"PAUSED "[Ll]utro,*) return 0 ;; esac; return 1; }
close_app() {
  ra_cmd CLOSE_CONTENT
  i=0; while [ $i -lt 15 ]; do sleep 1; i=$((i + 1)); ra_status; case "$ST" in CONTENTLESS*) break ;; esac; done
  sync
  log "appli Cocktails fermée (${i}s, état : ${ST:-pas de réponse})"
}

RESUME_SEEN=""; RESUME_T=0
consume_resume() {  # un jeu garé vient d'être relancé et repris : on retire sa sauvegarde (reprise une seule fois)
  [ -s "$RESUME_LIST" ] && [ -n "$PY" ] || return 0
  core_mapped || { RESUME_SEEN=""; return 0; }
  now
  [ $((NOW - RESUME_T)) -ge 10 ] || return 0             # au plus une question à RetroArch toutes les 10 s
  RESUME_T=$NOW
  ra_status
  case "$ST" in PLAYING*|PAUSED*) ;; *) RESUME_SEEN=""; return 0 ;; esac
  name=$(st_name)
  grep -qxF "$name" "$RESUME_LIST" || return 0
  if [ "$RESUME_SEEN" != "$name" ]; then RESUME_SEEN=$name; return 0; fi   # vu une 1re fois : on laisse le chargement finir
  rm -f "$STATES/$name.state.auto"
  grep -vxF "$name" "$RESUME_LIST" > "$RESUME_LIST.tmp"; mv -f "$RESUME_LIST.tmp" "$RESUME_LIST"
  ra_cmd "SHOW_MSG Partie reprise là où elle s'était arrêtée. Pour recommencer : menu, Redémarrer"
  log "« $name » relancé et repris : sauvegarde automatique retirée (la prochaine fois il repart de zéro)"
  RESUME_SEEN=""
}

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
PY=""; for p in python python2 python3; do command -v "$p" >/dev/null 2>&1 && [ -f "$CONF/attract-watch.py" ] && { PY=$p; break; }; done
log "start (binary $RABIN, mode $(mode), boot delay ${BOOT_DELAY}s, idle ${IDLE}s, ${RETRY_GAP}s between demos, activity ${PY:-shell})"
mark_activity
while [ -f "$ENABLED" ]; do
  watch_inputs
  sleep 5
  consume_resume
  now; last_act
  [ $((NOW - LAST_ACT)) -ge "$IDLE" ] || continue
  [ $((NOW - LAST_TRY)) -ge "$RETRY_GAP" ] || continue
  if [ -z "$(main_pid)" ]; then log "inactif mais RetroArch absent"; mark_activity; continue; fi
  if in_game; then
    idle=$((NOW - LAST_ACT))
    if is_app; then
      [ "$idle" -ge "$APP_IDLE" ] || continue
      log "inactif ${idle}s dans l'appli Cocktails -> démo"
      close_app; run_demo; mark_activity; continue
    fi
    if [ "$idle" -ge "$GAME_IDLE" ] && [ $((NOW - ${PARK_FAIL:-0})) -ge 600 ]; then
      if park_game; then log "inactif ${idle}s (jeu sauvegardé et fermé) -> démo"; run_demo; mark_activity; continue; fi
      PARK_FAIL=$NOW
    fi
    [ $((NOW - ${LAST_INGAME_LOG:-0})) -ge 600 ] && { log "inactif ${idle}s mais un jeu est chargé (${ST:-?}) : démo seulement après ${GAME_IDLE}s"; LAST_INGAME_LOG=$NOW; }
    continue
  fi
  log "inactif $((NOW - LAST_ACT))s dans le menu (${ST:-pas de réponse}) -> démo"
  run_demo
  mark_activity
done
log "attract.enabled missing: exiting"
