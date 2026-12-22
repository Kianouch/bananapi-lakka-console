#!/bin/sh
# reglages.sh — applique les choix de l'onglet « Réglages » (appli Lutro roms/reglages) et les fichiers de secours
# posés sur la partition LAKKA (FAT, lisible depuis n'importe quel PC). busybox sh.
#
#   reglages.sh early   (autostart.sh, AVANT son.sh / screen.sh / RetroArch, ne bloque pas)
#     - /flash/reset.txt présent : paramètres par défaut (720p + son jack+HDMI), fichier effacé, redémarrage si besoin
#     - /flash/son.txt (« jack », « hdmi » ou « both ») : copié dans son.mode puis effacé (appliqué une fois)
#     - nouvelle résolution pas encore confirmée (res.pending) : au 3e démarrage sans confirmation -> ancienne résolution
#   reglages.sh watch   (autostart.sh, en arrière-plan)
#     - nouvelle résolution : message à l'écran, un bouton de manette dans les 60 s la garde, sinon retour + redémarrage
#     - puis attend les demandes de l'appli (/storage/.config/reglages.request, un test de fichier par seconde) :
#         « son jack|hdmi|both » -> son.mode + son.sh boot + RetroArch relancé (le menu redémarre)
#         « res <mode> »         -> uEnv (screen.sh set, écriture prudente) + redémarrage, à confirmer après
#         « defaut »             -> 1280x720p60 + son both
# Journal : /storage/logs/reglages.log
CONF=/storage/.config
REQ=$CONF/reglages.request
PEND=$CONF/res.pending          # « <ancien mode> <démarrages sans confirmation> »
LOG=/storage/logs/reglages.log
DEF_RES=1280x720p60
MODES="1280x720p60 1920x1080p60 1024x768p60 1280x1024p60"
CONFIRM=60
PY=""; for p in python python2 python3; do command -v "$p" >/dev/null 2>&1 && { PY=$p; break; }; done

log() { mkdir -p /storage/logs; [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 65536 ] && mv -f "$LOG" "$LOG.1"
        echo "$(date '+%F %T') $*" >> "$LOG"; }
cur_res() { sed -n "s/.*disp\.screen0_output_mode=\([^ ']*\).*/\1/p" /flash/uEnv.txt | head -n1; }
flash_rm() { mount -o remount,rw /flash && rm -f "$@"; sync; mount -o remount,ro /flash; }
set_son() { echo "$1" > "$CONF/son.mode.tmp" && mv -f "$CONF/son.mode.tmp" "$CONF/son.mode" && sync; }
ra_msg() {  # message à l'écran (commandes réseau de RetroArch)
  [ -n "$PY" ] && $PY -c 'import socket,sys; socket.socket(socket.AF_INET,socket.SOCK_DGRAM).sendto(("SHOW_MSG "+sys.argv[1]).encode("utf-8"),("127.0.0.1",55355))' "$1" 2>/dev/null
}
set_res() { "$CONF/screen.sh" set "$1" >/dev/null 2>&1; }
restart_ra() {  # son.sh ne peut tester la carte son que RetroArch arrêté
  systemctl stop retroarch; sleep 1
  "$CONF/son.sh" boot >/dev/null 2>&1
  systemctl start retroarch
}
valid_mode() { for m in $MODES; do [ "$m" = "$1" ] && return 0; done; return 1; }

case "$1" in
early)
  if [ -e /flash/reset.txt ]; then
    flash_rm /flash/reset.txt /flash/son.txt
    set_son both; rm -f "$PEND"
    log "reset.txt (partition LAKKA) : paramètres par défaut, résolution $(cur_res) -> $DEF_RES, son both"
    if [ "$(cur_res)" != "$DEF_RES" ] && set_res "$DEF_RES"; then sync; reboot; exit 0; fi
  fi
  if [ -e /flash/son.txt ]; then
    m=$(tr -d ' \r\n' < /flash/son.txt | tr 'A-Z' 'a-z')
    case "$m" in both|jack|hdmi) set_son "$m"; log "son.txt (partition LAKKA) : son $m" ;;
                 *) log "son.txt ignoré (contenu « $m » : attendu jack, hdmi ou both)" ;; esac
    flash_rm /flash/son.txt
  fi
  if [ -e "$PEND" ]; then
    read -r old n < "$PEND"; case "$n" in ''|*[!0-9]*) n=0 ;; esac; n=$((n + 1))
    if [ "$n" -ge 3 ] && valid_mode "$old"; then
      rm -f "$PEND"; echo 0 > /storage/.cache/screen.quickboots; log "résolution $(cur_res) jamais confirmée (2 démarrages) -> retour à $old"
      set_res "$old" && { sync; reboot; exit 0; }
    else
      echo "$old $n" > "$PEND"; sync
    fi
  fi
  ;;
watch)
  if [ -e "$PEND" ]; then
    read -r old n < "$PEND"
    i=0; while [ $i -lt 120 ] && ! pidof retroarch >/dev/null; do sleep 1; i=$((i + 1)); done
    sleep 8
    rm -f /tmp/reglages.act; pids=""
    if [ -n "$PY" ]; then
      for d in /dev/input/event*; do $PY "$CONF/attract-watch.py" "$d" /tmp/reglages.act 2>/dev/null & pids="$pids $!"; done
    fi
    log "résolution $(cur_res) (avant : $old) : attente d'un bouton pendant ${CONFIRM}s"
    t=0; kept=0
    while [ $t -lt $CONFIRM ]; do
      [ -s /tmp/reglages.act ] && { kept=1; break; }
      [ $((t % 5)) = 0 ] && ra_msg "Nouvelle résolution : appuie sur un bouton de la manette pour la garder (sinon retour à l'ancienne dans $((CONFIRM - t)) s)"
      sleep 1; t=$((t + 1))
    done
    [ -n "$pids" ] && kill $pids 2>/dev/null
    rm -f /tmp/reglages.act
    if [ $kept = 1 ]; then
      rm -f "$PEND"; sync; log "résolution $(cur_res) confirmée à la manette"
      ra_msg "Résolution gardée !"
    elif valid_mode "$old"; then
      rm -f "$PEND"; log "résolution $(cur_res) pas confirmée en ${CONFIRM}s -> retour à $old"
      ra_msg "Pas de réponse : retour à l'ancienne résolution, la console redémarre…"
      set_res "$old"; sync; sleep 3; reboot; exit 0
    else
      rm -f "$PEND"
    fi
  fi
  while :; do
    if [ -e "$REQ" ]; then
      r=$(cat "$REQ"); rm -f "$REQ"; sync
      set -- $r
      case "$1" in
        son)
          case "$2" in both|jack|hdmi)
            log "demande : son $2"; sleep 2; set_son "$2"; restart_ra ;; esac ;;
        res)
          if valid_mode "$2" && [ "$2" != "$(cur_res)" ]; then
            old=$(cur_res); log "demande : résolution $old -> $2"; sleep 2
            if set_res "$2"; then echo "$old 0" > "$PEND"; sync; reboot; exit 0; fi
            log "écriture de uEnv impossible"
          else
            log "demande : résolution $2 (déjà active ou inconnue) -> rien à faire"; sleep 2; systemctl restart retroarch
          fi ;;
        defaut)
          log "demande : paramètres par défaut ($DEF_RES, son both)"; sleep 2
          set_son both; rm -f "$PEND"
          if [ "$(cur_res)" != "$DEF_RES" ] && set_res "$DEF_RES"; then sync; reboot; exit 0; fi
          restart_ra ;;
        *) log "demande inconnue : $r" ;;
      esac
    fi
    sleep 1
  done
  ;;
*) echo "usage : $0 early|watch"; exit 1 ;;
esac
exit 0
