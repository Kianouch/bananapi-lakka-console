#!/bin/sh
# Musique du menu (18/12, v2) : lecteur à part (mpg123), indépendant de RetroArch.
# La v1 (musique de fond intégrée à RetroArch) saccadait sur le Banana ; celle-ci est jouée à côté, via le
# mélangeur ALSA (dmix, cf. son.sh).
# - joue les MP3 de /storage/musique-menu au hasard, tous une fois avant de recommencer (pochette mélangée)
# - SEULEMENT dans le menu : coupé dès qu'un jeu ou la démo vidéo tourne, reprend (morceau suivant) au retour
# - en jeu : un simple test de /proc toutes les 2 s, et l'état demandé à RetroArch au plus toutes les 10 s
# - L / R des manettes dans le menu : morceau précédent / suivant (18/12 au soir), titre affiché à l'écran.
#   musique-touches.py lit les manettes et écrit prev/next dans /tmp/musique-menu.cmd ; ignoré en jeu ou en démo.
#   (Dans les listes du menu, L/R font aussi leur saut de page habituel de RetroArch.)
# Couper : touch /storage/.config/musique-menu.off (effet immédiat). Journal : /storage/logs/musique-menu.log
DIR=/storage/musique-menu
CONF=/storage/.config
LOG=/storage/logs/musique-menu.log
BAG=/tmp/musique-menu.bag
CMD=/tmp/musique-menu.cmd
HIST=/tmp/musique-menu.hist
mkdir -p /storage/logs
log() { [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 65536 ] && mv -f "$LOG" "$LOG.1"; echo "$(date '+%F %T') $*" >> "$LOG"; }

rm -f /storage/assets/sounds/bgm.ogg     # ancienne v1 (musique intégrée à RetroArch)
command -v mpg123 >/dev/null || { log "mpg123 absent : pas de musique"; exit 0; }
ls "$DIR"/*.mp3 >/dev/null 2>&1 || { log "aucun MP3 dans $DIR"; exit 0; }
PY=$(command -v python3 || command -v python)

main_pid() { pidof retroarch 2>/dev/null | awk '{print $1}'; }
core_mapped() { p=$(main_pid); [ -n "$p" ] && grep -q '_libretro\.so' "/proc/$p/maps" 2>/dev/null; }

next_track() {  # pioche dans la pochette ; pochette vide -> nouvel ordre au hasard (pas le même morceau 2 fois de suite)
  if [ ! -s "$BAG" ]; then
    ls "$DIR"/*.mp3 | awk -v s="$(od -An -N4 -tu4 /dev/urandom)" 'BEGIN{srand(s)} {print rand() "\t" $0}' | sort -n | cut -f2- > "$BAG"
    if [ "$(wc -l < "$BAG")" -gt 1 ] && [ "$(head -n1 "$BAG")" = "$LAST" ]; then
      { tail -n +2 "$BAG"; head -n1 "$BAG"; } > "$BAG.t" && mv -f "$BAG.t" "$BAG"
    fi
  fi
  T=$(head -n1 "$BAG"); tail -n +2 "$BAG" > "$BAG.t"; mv -f "$BAG.t" "$BAG"
  LAST=$T
}

show() {  # titre à l'écran (commande réseau de RetroArch), sans le numéro « NN - »
  t=$(basename "$1" .mp3); t=${t#[0-9][0-9] - }
  [ -n "$PY" ] && $PY -c 'import socket,sys; socket.socket(socket.AF_INET,socket.SOCK_DGRAM).sendto(("SHOW_MSG "+sys.argv[1]).encode("utf-8"),("127.0.0.1",55355))' "Musique : $t" 2>/dev/null
}
play() {  # $1 = morceau ; $2 = 1 pour afficher le titre
  T=$1; LAST=$T; echo "$T" >> "$HIST"
  T0=$(cut -d. -f1 /proc/uptime)
  mpg123 -q -o alsa -a default "$T" >/dev/null 2>>"$LOG" &
  PID=$!
  log "menu : $(basename "$T")"
  [ "${2:-0}" = 1 ] && show "$T"
}

PID=""; LAST=""; ST_T=0; MENU=0; T0=0; KPID=""
stop_music() { [ -n "$PID" ] && kill "$PID" 2>/dev/null; PID=""; }
trap 'stop_music; [ -n "$KPID" ] && kill "$KPID" 2>/dev/null; exit 0' INT TERM
rm -f "$CMD" "$HIST"
[ -n "$PY" ] && [ -f "$CONF/musique-touches.py" ] && { $PY "$CONF/musique-touches.py" 2>>"$LOG" & KPID=$!; }
log "démarrage ($(ls "$DIR"/*.mp3 | wc -l) morceaux)"
while :; do
  # /tmp/son.nodmix : pas de mélangeur ALSA (test de son.sh) -> pas de musique, pour ne pas gêner le son des jeux
  if [ -e "$CONF/musique-menu.off" ] || [ -e /tmp/son.nodmix ] || [ -z "$(main_pid)" ]; then
    MENU=0
  elif ! core_mapped; then
    MENU=1                                   # aucun cœur chargé : on est dans le menu
  else
    now=$(cut -d. -f1 /proc/uptime)
    # cœur en mémoire : jeu, démo… ou cœur resté après « Quitter le jeu ». On demande à RetroArch,
    # tout de suite si la musique joue (un jeu vient peut-être de démarrer), sinon au plus toutes les 10 s.
    if [ -n "$PID" ] || [ $((now - ST_T)) -ge 10 ]; then
      ST_T=$now
      ST=$([ -n "$PY" ] && $PY "$CONF/attract-status.py" 2>/dev/null)
      case "$ST" in CONTENTLESS*) MENU=1 ;; *) MENU=0 ;; esac
    fi
  fi
  if [ $MENU = 1 ]; then
    if [ -z "$PID" ] || ! kill -0 "$PID" 2>/dev/null; then
      if [ -n "$PID" ] && [ $(($(cut -d. -f1 /proc/uptime) - T0)) -lt 3 ]; then
        log "mpg123 s'est arrêté tout de suite (son occupé ?) : nouvel essai dans 15 s"; PID=""; sleep 15; continue
      fi
      next_track
      play "$T"
    elif [ -s "$CMD" ]; then                 # L / R pendant que la musique joue
      c=$(tail -n 1 "$CMD"); : > "$CMD"
      cur=$LAST; stop_music
      if [ "$c" = prev ]; then
        p=$(tail -n 2 "$HIST" | head -n 1)  # morceau d'avant (ou le même s'il n'y en a qu'un)
        [ -f "$p" ] || p=$cur
        [ "$p" != "$cur" ] && { echo "$cur"; cat "$BAG" 2>/dev/null; } > "$BAG.t" && mv -f "$BAG.t" "$BAG"   # l'actuel rejouera ensuite
        sed -i '$d' "$HIST"; sed -i '$d' "$HIST"
        play "$p" 1; log "L : précédent"
      else
        next_track; play "$T" 1; log "R : suivant"
      fi
    fi
    sleep 1
  else
    [ -e "$CMD" ] && rm -f "$CMD"
    [ -n "$PID" ] && { stop_music; log "jeu ou démo : musique coupée"; }
    sleep 2
  fi
done
