#!/bin/sh
# Mode démo vidéo (v8) — busybox sh.
# Actif seulement si /storage/.config/attract.enabled existe (désactivé par défaut).
# Au menu (aucun jeu lancé) et sans activité manette depuis IDLE s : arrête RetroArch,
# enchaîne des vidéos /storage/videos/*/*.mp4 avec le lecteur FFmpeg intégré de RetroArch,
# et revient au menu à la moindre action sur une manette. Ne joue JAMAIS pendant une partie.
#
# MODE TEST (fichier /storage/.config/attract.test présent) :
#   - inactivité 60 s ;
#   - UNE seule tentative par démarrage, puis désactivation (attract.enabled -> attract.disabled) ;
#   - v4 : la tentative essaie les variantes M, N, L dans l'ordre (VARIANTS) ; la première qui
#     tient plus de WIN_SECS s est GAGNANTE (notée dans le log et dans attract.winner) ;
#   v7 : VRAIE cause trouvée et corrigée. Bug de RetroArch 1.9.14 sur processeur 32 bits
#   (video_buffer.c, video_buffer_return_open_slot : head-- puis head %= capacity avec head en int64
#   et capacity en size_t 32 bits -> modulo SIGNÉ -> head = -1 -> le lecteur se bloque après ~3 images,
#   quel que soit le codec). Sur PC 64 bits le calcul tombe juste par hasard.
#   Correctif : /storage/bin/retroarch-demo = /usr/bin/retroarch avec UNE instruction changée
#   (0x27abe4 : bl __aeabi_ldivmod -> bl __aeabi_uldivmod). Utilisé UNIQUEMENT pour la démo ;
#   le menu et les jeux gardent /usr/bin/retroarch. Vérifié par sha256 avant usage, sinon repli.
#   T = vidéos H.264 légères AVEC son (videos-lite), lancement R, binaire corrigé  <- v7, essayé en 1er
#   v8 : test v7 sur le Pi = T a JOUÉ (« Content ran 29 s », 1773 images à 60 Hz). Ce qu'on voyait :
#   les étoiles AVANT (économiseur à 120 s < démo) et le menu nu APRÈS (fin de vidéo -> cœur vide).
#   -> économiseur à 600 s écrit dans la config, coupe à VIDEO_SECS=26 s (vidéos de 28 à 30 s),
#      load_dummy_on_core_shutdown=false, mode normal ; 3 échecs vidéo d'affilée -> bascule en diaporama P.
#   X = vidéos MUETTES H.264 (/storage/videos-silent/*/*.mp4), lancement R  <- v6, piste principale
#   Y = vidéos MUETTES MPEG-1 (/storage/videos-silent-mpg/*/*.mpg), lancement R
#   (v5 : S = image figée. Cause trouvée dans ffmpeg_core.c 1.9.14 : avec une piste son, le thread de
#    décodage et la boucle principale peuvent s'attendre mutuellement (fifo audio pleine <-> image
#    attendue), sans message. Sans piste son du tout, ce chemin n'existe plus.)
#   Une variante dont le processus ne consomme presque plus de CPU (FREEZE_TICKS) est figée -> échec.
#   - journal --verbose de chaque variante : /storage/logs/attract-<A|B|C>.log
#   M = vidéos MPEG-1/MP2 (/storage/videos-basic/*/*.mpg), lancement A
#   N = vidéos MPEG-1 .mpg, lancement C (sans son, sans vidéo threadée)
#   L = vidéos H.264 baseline légères (/storage/videos-lite/*/*.mp4), lancement A
#   S = .mpg, lancement R : rendu LOGICIEL forcé (attract-swrender.cfg)  <- v5, piste principale
#   U = .mpg, lancement R2 : rendu logiciel + sans son (v4 : N, .mpg sans son, ne plantait pas mais
#       « Video deadlock detected » = image figée)
#   T = .mp4 H.264 léger, lancement R
#   R2 = comme A + attract-safe.cfg + attract-swrender.cfg
#   Une variante qui écrit « deadlock » dans son log compte comme un échec (image figée).
#   P = diaporama (dernier recours) : captures /storage/thumbnails/*/Named_Snaps/*.png, lancement I,
#       une image toutes les SLIDE_SECS s en mode normal
#   R = comme A + attract-swrender.cfg
#   I = comme A + attract-image.cfg (visualiseur d'images intégré)
#   (v4 : M, N et L plantaient aussi : le format n'était pas en cause -> chemin GL du lecteur.)
#   A = retroarch --appendconfig=attract-retroarch.cfg <vidéo>
#   B = même contexte que retroarch.service (systemd-run), config complète SANS appendconfig
#   C = comme A + attract-safe.cfg (sans son, sans vidéo threadée)
#   (v3 : A, B et C plantaient tous après ~4 s sur les .mp4 H.264 High d'origine.)
# La config de RetroArch est sauvegardée avant la démo et restaurée avant de relancer le menu.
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
VIDEO_SECS=${VIDEO_SECS:-26}
MIN_PLAY=${MIN_PLAY:-10}
WIN_SECS=${WIN_SECS:-20}
RETRY_GAP=${RETRY_GAP:-600}
BOOT_DELAY=${BOOT_DELAY:-60}
SAVER_DEMO=600
SAVER_NORMAL=120
FAILS=0
LAST_TRY=-100000
VAR=""
VARIANTS=${VARIANTS:-"T X P"}
DEMO_BIN=/storage/bin/retroarch-demo
DEMO_SHA=4a49eb346c22d79549c7f10ccffb53adc1c99f05077f37011744fb25b6185823
FREEZE_TICKS=${FREEZE_TICKS:-30}   # < 0,3 s de CPU en 5 s = figé
IMG=$CONF/attract-image.cfg
SLIDE_SECS=${SLIDE_SECS:-8}
SWR=$CONF/attract-swrender.cfg
RASAVE=/tmp/attract-retroarch.cfg.saved

[ -f "$ENABLED" ] || exit 0
mkdir -p /storage/logs
# Binaire de la démo : le RetroArch corrigé s'il est intact, sinon l'original
RABIN=/usr/bin/retroarch
if [ -f "$DEMO_BIN" ] && [ "$(sha256sum "$DEMO_BIN" | cut -d' ' -f1)" = "$DEMO_SHA" ]; then
  if grep -q ' /storage .*noexec' /proc/mounts || ! [ -x "$DEMO_BIN" ]; then
    RABIN="/usr/lib/ld-linux-armhf.so.3 $DEMO_BIN"
  else
    RABIN=$DEMO_BIN
  fi
fi
if [ -f "$TESTFLAG" ]; then TEST=1; IDLE=${IDLE:-60}; else TEST=0; IDLE=${IDLE:-180}; fi

up() { cut -d. -f1 /proc/uptime; }

log() {
  if [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 204800 ]; then mv -f "$LOG" "$LOG.1"; fi
  echo "$(date '+%Y-%m-%d %H:%M:%S') [up $(up)s] $*" >> "$LOG"
}

set_saver() {  # $1 = secondes ; ne touche qu'à menu_screensaver_timeout (config + copie sauvegardée)
  for f in "$RACFG" "$RASAVE"; do
    [ -f "$f" ] || continue
    grep -q '^menu_screensaver_timeout = ' "$f" || continue
    sed -i "s/^menu_screensaver_timeout = .*/menu_screensaver_timeout = \"$1\"/" "$f"
  done
}

# --- Lancement / suivi / arrêt d'une variante -------------------------------------
DEMO_PID=""
method_of() { case "$1" in M|L) echo A ;; N) echo C ;; S|T|X|Y) echo R ;; U) echo R2 ;; P) echo I ;; *) echo "$1" ;; esac; }
glob_of() {
  case "$1" in
    M|N|S|U) echo "/storage/videos-basic/*/*.mpg" ;;
    L|T)   echo "/storage/videos-lite/*/*.mp4" ;;
    X)     echo "/storage/videos-silent/*/*.mp4" ;;
    Y)     echo "/storage/videos-silent-mpg/*/*.mpg" ;;
    P)     echo "/storage/thumbnails/*/Named_Snaps/*.png" ;;
    *)   echo "/storage/videos/*/*.mp4" ;;
  esac
}
start_variant() {  # $1 = variante, $2 = vidéo
  vlog=/storage/logs/attract-$1.log
  echo "=== $(date '+%F %T') variante $1 (méthode $(method_of "$1")) : $2" >> "$vlog"
  case "$(method_of "$1")" in
    A) $RABIN --verbose --appendconfig="$APPEND" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
    C) $RABIN --verbose --appendconfig="$APPEND|$SAFE" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
    I) $RABIN --verbose --appendconfig="$APPEND|$IMG" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
    R) $RABIN --verbose --appendconfig="$APPEND|$SWR" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
    R2) $RABIN --verbose --appendconfig="$APPEND|$SAFE|$SWR" "$2" >> "$vlog" 2>&1 & DEMO_PID=$! ;;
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
  if [ "$(method_of "$VAR")" = B ]; then systemctl is-active --quiet "$UNIT"; else kill -0 "$DEMO_PID" 2>/dev/null; fi
}
stop_variant() {
  if [ "$(method_of "$VAR")" = B ]; then
    systemctl stop "$UNIT" >/dev/null 2>&1; systemctl reset-failed "$UNIT" >/dev/null 2>&1
  elif [ -n "$DEMO_PID" ]; then
    kill "$DEMO_PID" 2>/dev/null; sleep 1; kill -9 "$DEMO_PID" 2>/dev/null
  fi
  DEMO_PID=""
}

restore() {
  stop_variant
  # remet la config du menu telle qu'elle était avant la démo (look, chemins...)
  [ -s "$RASAVE" ] && cp -f "$RASAVE" "$RACFG" && sync
  systemctl start retroarch
}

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

cpu_ticks() {  # utime+stime du processus de la démo (0 si inconnu)
  [ -n "$DEMO_PID" ] && awk '{print $14 + $15}' "/proc/$DEMO_PID/stat" 2>/dev/null || echo 0
}

main_pid() { pidof retroarch | awk '{print $1}'; }
in_game() {
  p=$(main_pid); [ -n "$p" ] || return 1
  grep -q '_libretro\.so' "/proc/$p/maps" 2>/dev/null
}

random_video() {  # vidéo au hasard pour la variante $VAR
  g=$(glob_of "$VAR")
  n=$(ls $g 2>/dev/null | wc -l)
  [ "$n" -gt 0 ] || return 1
  i=$(( $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % n + 1 ))
  ls $g | sed -n "${i}p"
}

# Joue UNE vidéo avec la variante $VAR. Code retour :
#   0 = a joué au moins MIN_PLAY s (fin normale ou coupée à VIDEO_SECS)
#   1 = s'est arrêtée trop tôt (échec)   2 = activité manette (retour au menu demandé)
# PLAYED = durée de lecture observée.
play_one() {
  v=$1; vlog=/storage/logs/attract-$VAR.log; l0=0; [ -f "$vlog" ] && l0=$(wc -l < "$vlog")
  start_variant "$VAR" "$v"; t0=$(up); PLAYED=0; c0=-1; nextc=10
  while :; do
    sleep 1
    PLAYED=$(( $(up) - t0 ))
    [ "$(last_activity)" -gt "$DEMO_START" ] && return 2
    if tail -n +"$((l0 + 1))" "$vlog" 2>/dev/null | grep -qi 'deadlock'; then
      log "variante $VAR : « deadlock » dans le log après ${PLAYED}s (image figée) -> échec"
      stop_variant; return 1
    fi
    if ! variant_alive; then
      DEMO_PID=""
      [ "$PLAYED" -lt "$MIN_PLAY" ] && return 1
      return 0
    fi
    if [ "$VAR" != P ] && [ "$PLAYED" -ge "$nextc" ]; then
      c=$(cpu_ticks); el=$((PLAYED - nextc + 5))
      if [ "$c0" -ge 0 ] && [ $((c - c0)) -lt "$FREEZE_TICKS" ]; then
        log "variante $VAR : presque plus de CPU ($((c - c0)) ticks en ~${el}s) après ${PLAYED}s (image figée) -> échec"
        stop_variant; return 1
      fi
      c0=$c; nextc=$((PLAYED + 5))
    fi
    [ "$PLAYED" -ge "$VIDEO_SECS" ] && { stop_variant; return 0; }
  done
}

begin_demo() {
  LAST_TRY=$(up)
  log "démo : arrêt de RetroArch"
  systemctl stop retroarch
  sleep 1
  cp -f "$RACFG" "$RASAVE" 2>/dev/null   # RetroArch vient de sauver sa config en sortant
  [ -f /run/libreelec/retroarch.conf ] && . /run/libreelec/retroarch.conf
  export HOME=/storage ALSA_CARD LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-/usr/lib:/tmp/cores}"
  DEMO_START=$(up)
}

# --- Tentative en mode test : A puis B puis C ---------------------------------------
test_attempt() {
  begin_demo
  found=""
  for VAR in $VARIANTS; do
    v=$(random_video) || { log "TEST variante $VAR : aucune vidéo ($(glob_of "$VAR"))"; continue; }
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
  VAR=$(cat "$WINNER" 2>/dev/null); case "$VAR" in A|B|C|M|N|L|S|T|U|P|X|Y) ;; *) VAR=T ;; esac
  [ "$VAR" = P ] && VIDEO_SECS=$SLIDE_SECS
  begin_demo
  while :; do
    v=$(random_video) || { log "aucune vidéo ($(glob_of "$VAR"))"; restore; return; }
    log "vidéo ($VAR) : $v"
    play_one "$v"; rc=$?
    case $rc in
      2) log "activité manette : retour au menu"; restore; return ;;
      1) FAILS=$((FAILS + 1)); log "ECHEC $FAILS/3 : arrêt après ${PLAYED}s ($v)"
         if [ "$FAILS" -ge 3 ]; then
           if [ "$VAR" != P ]; then
             log "3 échecs vidéo d'affilée : bascule sur le diaporama (P)"
             echo P > "$WINNER"; FAILS=0; restore; return
           fi
           disable_demo "3 échecs consécutifs"; restore; exit 1
         fi
         restore
         return ;;
      0) FAILS=0 ;;
    esac
  done
}

# --- Boucle principale -----------------------------------------------------------
set_saver "$SAVER_DEMO"
log "démarrage v7 (binaire $RABIN, variantes $VARIANTS, test=$TEST, attente ${BOOT_DELAY}s, inactivité ${IDLE}s, ${RETRY_GAP}s entre tentatives)"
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
