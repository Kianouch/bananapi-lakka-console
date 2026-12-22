#!/bin/sh
# Horloge "fake-hwclock" : le M1 n'a ni pile RTC ni réseau.
# Au boot : remet l'heure à la dernière valeur sauvegardée si l'horloge est en retard.
# Ensuite : sauvegarde l'heure toutes les 5 min (usure de la SD : 1 petite écriture / 5 min) (écriture atomique).
F=/storage/.cache/fakeclock
if [ -s "$F" ]; then
  saved=$(cat "$F" 2>/dev/null)
  now=$(date +%s)
  case "$saved" in ''|*[!0-9]*) saved=0 ;; esac
  if [ "$now" -lt "$saved" ]; then
    date -s "@$saved" >/dev/null 2>&1 || date -u -s "$(date -u -d "@$saved" '+%Y-%m-%d %H:%M:%S')" >/dev/null 2>&1
  fi
fi
while :; do
  sleep 300
  # no global sync: ext4 commits within 5 s anyway, and sync would flush every filesystem each minute
  date +%s > "$F.tmp" && mv -f "$F.tmp" "$F"
done
