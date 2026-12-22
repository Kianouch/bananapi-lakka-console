#!/bin/sh
# health.sh — journal de santé (busybox sh), lancé en arrière-plan par autostart.sh.
# But : comprendre les extinctions brutales (alim ? chauffe ?). Toutes les STEP s, une ligne dans
# /storage/logs/health.log : heure, uptime, charge, fréquence CPU, puis chaque tension / courant / température
# trouvé au boot (power_supply de l'AXP209, thermal, hwmon, dossier i2c de l'AXP).
# - « === boot » à chaque démarrage, avec la liste des capteurs trouvés et les lignes noyau axp/power/voltage ;
# - « --- arrêt propre (SIGTERM) » quand Lakka s'éteint ou redémarre normalement.
#   Une ligne « === boot » qui suit directement une ligne de mesure (sans « arrêt propre ») = coupure brutale ;
#   la dernière mesure dit à quoi ressemblaient tension et température juste avant.
# Léger : lectures par le builtin read (pas de fork), 1 ligne toutes les 5 min sans sync forcé (ext4 valide toutes les 5 s).
# Taille bornée : rotation en health.log.1 après MAXLINES lignes (1000 lignes ≈ 3,5 jours d'allumage ≈ 450 Ko, x2 au plus).
# Supprimer ce fichier pour l'arrêter.

LOG=/storage/logs/health.log
STEP=${STEP:-300}   # 5 min : l'alim est réglée, mode léger
MAXLINES=${MAXLINES:-1000}
mkdir -p /storage/logs

rd() { v=; { read -r v < "$1"; } 2>/dev/null; }
up() { rd /proc/uptime; v=${v%%.*}; }
stamp() { T=$(date '+%F %T'); }
emit() { stamp; echo "$T $*" >> "$LOG"; n=$((n + 1)); }

n=$( { wc -l < "$LOG"; } 2>/dev/null); case "$n" in ''|*[!0-9]*) n=0 ;; esac
rotate() { [ "$n" -ge "$MAXLINES" ] && { mv -f "$LOG" "$LOG.1"; n=0; }; }

# Capteurs : cherchés une seule fois (un find au boot, puis plus jamais de fork pour les lire)
SENS=$( {
  for f in /sys/class/power_supply/*/voltage_now /sys/class/power_supply/*/current_now \
           /sys/class/power_supply/*/temp /sys/class/power_supply/*/online \
           /sys/class/thermal/thermal_zone*/temp /sys/class/hwmon/hwmon*/temp*_input \
           /sys/class/hwmon/hwmon*/device/temp*_input; do
    [ -r "$f" ] && echo "$f"
  done
  find /sys/devices/platform/sunxi-i2c* -maxdepth 5 -path '*0034*' \
       \( -name '*volt*' -o -name '*temp*' -o -name '*vbus*' -o -name '*acin*' -o -name '*curr*' \) \
       -type f 2>/dev/null
} | head -n 16 )
CPUF=/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq
CPUM=/sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq

short() {  # nom court d'un capteur : ac/voltage_now, thermal_zone0/temp, ...
  s=${1%/*}; s=${s##*/}; S="$s/${1##*/}"
}

trap 'emit "--- arrêt propre (SIGTERM)"; sync; exit 0' TERM INT

rotate
up; emit "=== boot up=${v}s, cpu max=$(cat "$CPUM" 2>/dev/null), capteurs : $(echo $SENS)"
dmesg 2>/dev/null | grep -i -E 'axp|power|volt|brown|thermal|temp' | tail -n 8 | sed 's/^/    noyau: /' >> "$LOG"
sync

while :; do
  rotate
  up; u=$v
  rd /proc/loadavg; set -- $v; l="$1 $2 $3"
  rd "$CPUF"; c=$v
  line="up=$u load=$l cpu=$c"
  for f in $SENS; do rd "$f"; short "$f"; line="$line $S=$v"; done
  emit "$line"
  # pas de sync forcé : ext4 valide de lui-même toutes les 5 s (usure de la SD)
  sleep "$STEP" &
  wait $!          # sleep en arrière-plan + wait : le trap SIGTERM passe tout de suite
done
