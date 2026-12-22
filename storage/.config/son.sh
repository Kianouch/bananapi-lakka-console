#!/bin/sh
# son.sh — choix de la sortie son (busybox sh). Usage en SSH :  son.sh both | jack | hdmi | show
#   both : jack + HDMI en même temps (défaut) ; jack : prise 3,5 mm seule ; hdmi : HDMI seul.
# Le choix est gardé dans /storage/.config/son.mode et réappliqué à chaque démarrage (son.sh boot, lancé par
# autostart.sh avant RetroArch). Repli automatique : si une carte son manque au démarrage, on prend l'autre
# pour ce démarrage-là (le choix enregistré ne change pas). Log : /storage/logs/son.log
# Après un changement en SSH : systemctl restart retroarch (RetroArch ouvre le son au lancement).
D=/storage/.config
MODE_F=$D/son.mode
LOG=/storage/logs/son.log
log() { mkdir -p /storage/logs; [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 65536 ] && mv -f "$LOG" "$LOG.1"; echo "$(date '+%F %T') $*" >> "$LOG"; }
apply() {  # $1 = both|jack|hdmi -> copie atomique du modèle
  [ -f "$D/asound.conf.$1" ] || { log "ERREUR : $D/asound.conf.$1 introuvable"; return 1; }
  cmp -s "$D/asound.conf.$1" "$D/asound.conf" && return 0
  cp -f "$D/asound.conf.$1" "$D/asound.conf.tmp" && mv -f "$D/asound.conf.tmp" "$D/asound.conf" && sync
}
has() { [ -d "/proc/asound/$1" ]; }
selftest() {  # joue 0,1 s de silence sur « default » à 48000 puis 44100 Hz : la chaîne ALSA s'ouvre-t-elle vraiment ?
  # (pas de « timeout » dans l'image : aplay en arrière-plan, tué au bout de 5 s s'il reste bloqué)
  for r in 48000 44100; do
    head -c $((r / 10 * 4)) /dev/zero > /tmp/son.silence
    aplay -q -D default -t raw -f S16_LE -c 2 -r "$r" /tmp/son.silence 2>>"$LOG" &
    p=$!; n=0
    while kill -0 "$p" 2>/dev/null && [ $n -lt 10 ]; do sleep 0.5; n=$((n + 1)); done
    kill -0 "$p" 2>/dev/null && { kill "$p"; log "aplay bloqué à $r Hz"; return 1; }
    wait "$p" || return 1
  done
  rm -f /tmp/son.silence
}
selftest2() {  # mélangeur (dmix) : deux lectures EN MÊME TEMPS doivent réussir (RetroArch + musique du menu)
  head -c 96000 /dev/zero > /tmp/son.silence2
  aplay -q -D default -t raw -f S16_LE -c 2 -r 48000 /tmp/son.silence2 2>>"$LOG" & p1=$!
  aplay -q -D default -t raw -f S16_LE -c 2 -r 48000 /tmp/son.silence2 2>>"$LOG" & p2=$!
  n=0; while { kill -0 "$p1" 2>/dev/null || kill -0 "$p2" 2>/dev/null; } && [ $n -lt 10 ]; do sleep 0.5; n=$((n + 1)); done
  kill "$p1" "$p2" 2>/dev/null
  wait "$p1" && wait "$p2"; r=$?
  rm -f /tmp/son.silence2; return $r
}
mode=$(cat "$MODE_F" 2>/dev/null); case "$mode" in both|jack|hdmi) ;; *) mode=both ;; esac
# Sans clavier : onglet Réglages de la console, ou son.txt sur la partition LAKKA (lu une fois par reglages.sh early).
case "$1" in
  boot)
    i=0; while [ $i -lt 5 ] && ! { has sunxicodec && has sunxisndhdmi; }; do sleep 1; i=$((i + 1)); done  # pilotes son pas encore prêts ?
    eff=$mode
    case "$mode" in
      both) has sunxisndhdmi || eff=jack; has sunxicodec || eff=hdmi ;;
      jack) has sunxicodec || eff=hdmi ;;
      hdmi) has sunxisndhdmi || eff=jack ;;
    esac
    [ "$eff" != "$mode" ] && log "repli : mode $mode demandé, carte absente -> $eff pour ce démarrage ($(ls /proc/asound 2>/dev/null | tr '\n' ' '))"
    rm -f /tmp/son.nodmix
    apply "$eff" || exit 0
    mix="avec mélangeur"
    if command -v aplay >/dev/null && ! { selftest && selftest2; }; then
      log "test ALSA avec mélangeur (dmix) en échec en mode $eff -> sans mélangeur (pas de musique de menu)"
      touch /tmp/son.nodmix; mix="sans mélangeur"; apply "$eff.direct"
      if ! selftest; then
        log "test ALSA en échec en mode $eff"
        if [ "$eff" != jack ] && has sunxicodec; then eff=jack; apply jack.direct; log "repli : jack seul pour ce démarrage"; fi
      fi
    fi
    log "démarrage : son $eff ($mix)"
    log "noyau : $(grep -o 'hdmi\.audio=[^ ]*' /proc/cmdline)"
    # diagnostic (pour comprendre une carte HDMI absente) : cartes vues, lignes noyau son/HDMI, puis revue à +30 s et +120 s
    { echo "--- /proc/asound/cards :"; cat /proc/asound/cards 2>&1
      echo "--- noyau (son / hdmi) :"; dmesg 2>/dev/null | grep -i -E 'hdmi|snd|sound|audio|codec|alsa|asoc|pclk|edid|preferred|patching|failed to register' | tail -n 40
    } >> "$LOG" 2>&1
    ( w=0; for t in 30 90; do sleep "$t"; w=$((w + t)); log "revue à +$w s : cartes = $(ls -d /proc/asound/sunxi* 2>/dev/null | sed 's|.*/||' | tr '\n' ' ')"; done
      dmesg 2>/dev/null | grep -i -E 'hdmi|snd|sound|audio' | tail -n 10 | sed 's/^/    /' >> "$LOG" ) &
    ;;
  both|jack|hdmi) echo "$1" > "$MODE_F" && apply "$1" && log "choix : $1" && echo "OK : son $1 (systemctl restart retroarch pour l'appliquer)" ;;
  uenv0)  # annule le passage à EDID:1 posé par update-sd.sh (effet au prochain démarrage ; copie : /flash/uEnv.before-son)
    mount -o remount,rw /flash && sed -i 's/hdmi\.audio=EDID:1/hdmi.audio=EDID:0/' /flash/uEnv.txt; sync; mount -o remount,ro /flash
    log "uEnv : retour à hdmi.audio=EDID:0"; echo "OK : EDID:0 au prochain démarrage" ;;
  show|"") echo "choix : $mode"; echo "cartes : $(ls -d /proc/asound/sunxi* 2>/dev/null | sed 's|.*/||' | tr '\n' ' ')"; head -n1 "$D/asound.conf" ;;
  *) echo "usage : $0 both|jack|hdmi|show|uenv0"; exit 1 ;;
esac
