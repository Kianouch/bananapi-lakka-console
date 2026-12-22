#!/bin/sh
# Changement de mode d'écran SANS PC — « coupe-courant rapide » (busybox sh).
#
# Utilisation (pas d'image / « out of range ») :
#   allumer, attendre ~20 s, débrancher ; recommencer une 2e fois ;
#   à la 3e mise sous tension, laisser faire : le Pi passe au mode suivant et redémarre tout seul.
# Modes, dans l'ordre (boucle) : voir MODES ci-dessous ; le mode courant est lu dans /flash/uEnv.txt.
#
# Principe : chaque démarrage incrémente un compteur (/storage/.cache/screen.quickboots) ;
# après STABLE s de fonctionnement il est remis à 0. Si au démarrage le compteur vaut déjà QUICK,
# c'est que les QUICK démarrages précédents ont été coupés avant STABLE s : on change de mode.
#
# Aussi utilisable en SSH :  screen.sh next | screen.sh set 1024x768p60 | screen.sh show
#
# Lancé en arrière-plan par autostart.sh (argument « boot »).

MODES="${SCREEN_MODES:-1280x720p60 1024x768p60 1280x1024p60}"
QUICK=${QUICK:-2}
STABLE=${STABLE:-60}
CNT=/storage/.cache/screen.quickboots
UENV=/flash/uEnv.txt
LOG=/storage/logs/screen.log

log() { mkdir -p /storage/logs; echo "$(date '+%F %T') $*" >> "$LOG"; }

current_mode() {
  sed -n "s/.*disp\.screen0_output_mode=\([^ ']*\).*/\1/p" "$UENV" | head -n1
}

next_mode() {  # mode qui suit $1 dans MODES (le premier si $1 inconnu ou dernier)
  first=""; take=0
  for m in $MODES; do
    [ -z "$first" ] && first=$m
    [ "$take" = 1 ] && { echo "$m"; return; }
    [ "$m" = "$1" ] && take=1
  done
  echo "$first"
}

write_mode() {  # écrit le mode $1 dans /flash/uEnv.txt (FAT) de façon prudente
  new=$1
  [ -f "$UENV" ] || { log "ERREUR : $UENV introuvable"; return 1; }
  grep -q 'disp\.screen0_output_mode=' "$UENV" || { log "ERREUR : pas de disp.screen0_output_mode dans $UENV"; return 1; }
  mount -o remount,rw /flash || { log "ERREUR : remount rw /flash"; return 1; }
  cp -f "$UENV" /flash/uEnv.prev
  sed "s/disp\.screen0_output_mode=[^ ']*/disp.screen0_output_mode=$new/" "$UENV" > /flash/uEnv.tmp
  if grep -q "disp\.screen0_output_mode=$new" /flash/uEnv.tmp; then
    sync; mv -f /flash/uEnv.tmp "$UENV"; sync
    ok=0
  else
    rm -f /flash/uEnv.tmp; ok=1
  fi
  mount -o remount,ro /flash
  [ $ok = 0 ] && log "mode écran : $(sed -n "s/.*screen0_output_mode=\([^ ']*\).*/\1/p" /flash/uEnv.prev) -> $new"
  return $ok
}

save_cnt() { echo "$1" > "$CNT.tmp" && mv -f "$CNT.tmp" "$CNT" && sync; }

case "$1" in
  boot)
    c=$(cat "$CNT" 2>/dev/null); case "$c" in ''|*[!0-9]*) c=0 ;; esac
    [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 102400 ] && mv -f "$LOG" "$LOG.1"
    log "démarrage : mode $(current_mode), compteur de démarrages courts = $c/$QUICK"
    if [ "$c" -ge "$QUICK" ]; then
      cur=$(current_mode); nxt=$(next_mode "$cur")
      log "$c démarrages courts d'affilée : changement d'écran $cur -> $nxt, puis redémarrage"
      save_cnt 0
      write_mode "$nxt" && { sync; sleep 2; reboot; exit 0; }
    else
      save_cnt $((c + 1))
      sleep "$STABLE"
      save_cnt 0
      log "stable depuis ${STABLE}s : compteur remis à 0"
    fi
    ;;
  next) write_mode "$(next_mode "$(current_mode)")" && echo "OK, redémarre pour appliquer : reboot" ;;
  set)  [ -n "$2" ] && write_mode "$2" && echo "OK, redémarre pour appliquer : reboot" ;;
  show|"") echo "mode actuel : $(current_mode)"; echo "ordre : $MODES"; echo "compteur : $(cat "$CNT" 2>/dev/null)" ;;
  *) echo "usage : $0 [show|next|set <mode>|boot]"; exit 1 ;;
esac
