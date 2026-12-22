#!/bin/sh
# garde.sh — entretien au démarrage (busybox sh), lancé par autostart.sh AVANT RetroArch, en premier.
# But : que la console tourne des années sans maintenance, même débranchée à la sauvage.
#  1. Restaure depuis /storage/.config/reference/ tout fichier clé absent, vide ou tronqué :
#     retroarch.cfg, playlists, favoris. (Une coupure pendant une écriture peut laisser un fichier vide.)
#  2. Désactive les « core dumps » (100 Mo chacun dans /storage/.cache/cores à chaque plantage de RetroArch)
#     et supprime ceux qui traînent.
#  3. Plafond global du dossier /storage/logs (LOGMAX Ko) : supprime d'abord les vieux .1 / .prev.
#  4. Supprime les fichiers temporaires oubliés (*.tmp) de nos scripts dans /storage.
# Tout est noté dans /storage/logs/garde.log (borné). Ne bloque jamais : quelques lectures, rien de lourd.

REF=/storage/.config/reference
LOG=/storage/logs/garde.log
LOGMAX=${LOGMAX:-8192}   # Ko
mkdir -p /storage/logs
[ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 65536 ] && mv -f "$LOG" "$LOG.1"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
fixed=0

restore() {  # $1 = fichier vivant, $2 = référence, $3 = raison
  [ -s "$2" ] || return 0
  [ -e "$1" ] && cp -f "$1" "$1.abime" 2>/dev/null   # garde la version abîmée pour comprendre
  cp -f "$2" "$1.tmp" && mv -f "$1.tmp" "$1" && { log "restauré : $1 ($3)"; fixed=$((fixed + 1)); }
}

# 1a. retroarch.cfg : absent, vide, ou coupé avant la fin (RetroArch écrit les clés dans l'ordre alphabétique)
CFG=/storage/.config/retroarch/retroarch.cfg
if [ ! -s "$CFG" ]; then restore "$CFG" "$REF/retroarch/retroarch.cfg" "absent ou vide"
else
  for k in audio_driver input_joypad_driver menu_driver video_driver xmb_theme; do
    grep -q "^$k = " "$CFG" || { restore "$CFG" "$REF/retroarch/retroarch.cfg" "clé $k manquante"; break; }
  done
  [ "$(tail -c 1 "$CFG" | od -An -c | tr -d ' ')" = '\n' ] || restore "$CFG" "$REF/retroarch/retroarch.cfg" "dernière ligne coupée"
fi

# 1b. playlists et favoris (JSON) : absents, vides, ou ne finissant pas par « } »
lpl_ok() { [ -s "$1" ] && grep -q '"items"' "$1" && [ "$(tail -c 16 "$1" | tr -d ' \n\r\t' | tail -c 1)" = "}" ]; }
for r in "$REF"/playlists/*.lpl; do
  [ -f "$r" ] || continue
  f="/storage/playlists/${r##*/}"
  lpl_ok "$f" || restore "$f" "$r" "playlist absente ou abîmée"
done
f=/storage/.config/retroarch/content_favorites.lpl
[ -e "$f" ] && ! lpl_ok "$f" && restore "$f" "$REF/retroarch/content_favorites.lpl" "favoris abîmés"
for f in /storage/.config/retroarch/content_*history.lpl; do   # historiques : pas de référence, on repart à vide
  [ -e "$f" ] || continue
  [ -s "$f" ] && ! lpl_ok "$f" && { mv -f "$f" "$f.abime"; log "historique abîmé mis de côté : $f"; }
done

# 1c. (18/12) historique et favoris : retire les entrées dont le jeu n'existe plus (jeu retiré de la carte). Copie d'avant dans <fichier>.avant-nettoyage. python2 de Lakka ; sinon rien.
for f in /storage/.config/retroarch/content_history.lpl /storage/.config/retroarch/content_favorites.lpl; do
  [ -s "$f" ] && command -v python >/dev/null 2>&1 || continue
  r=$(python - "$f" <<'EOF' 2>/dev/null
import io, json, os, sys, shutil
from collections import OrderedDict
f = sys.argv[1]
d = json.load(io.open(f, encoding="utf-8"), object_pairs_hook=OrderedDict)
keep, gone = [], []
for it in d.get("items", []):
    p = (it.get("path") or "").split("#")[0]
    if p.startswith("/storage/roms/") and not os.path.exists(p):
        gone.append(it.get("label") or os.path.basename(p))
    else:
        keep.append(it)
if gone:
    shutil.copy2(f, f + ".avant-nettoyage")
    d["items"] = keep
    tmp = f + ".tmp"
    t = json.dumps(d, indent=2, separators=(",", ": "), ensure_ascii=False)
    with io.open(tmp, "w", encoding="utf-8") as o:
        o.write(t if not isinstance(t, bytes) else t.decode("utf-8"))
        o.write(u"\n")
    os.rename(tmp, f)
    print(", ".join(g.encode("utf-8") if not isinstance(g, str) else g for g in gone))
EOF
)
  [ -n "$r" ] && { log "$(basename "$f") : retiré (jeu absent) : $r"; fixed=$((fixed + 1)); }
done

# 2. pas de core dumps sur la carte
echo '|/bin/true' > /proc/sys/kernel/core_pattern 2>/dev/null
n=0; for c in /storage/.cache/cores/core.*; do [ -f "$c" ] && rm -f "$c" && n=$((n + 1)); done
[ "$n" -gt 0 ] && log "$n core dump(s) supprimé(s) de /storage/.cache/cores"

# 3. plafond du dossier logs
used=$(du -sk /storage/logs 2>/dev/null | cut -f1)
if [ "${used:-0}" -gt "$LOGMAX" ]; then
  for f in /storage/logs/*.1 /storage/logs/*/*.prev /storage/logs/*.abime; do [ -f "$f" ] && rm -f "$f"; done
  used2=$(du -sk /storage/logs | cut -f1)
  if [ "$used2" -gt "$LOGMAX" ]; then   # encore trop : on vide les journaux courants (ils repartent de zéro)
    for f in /storage/logs/*.log /storage/logs/*/*.bin; do [ -f "$f" ] && : > "$f"; done
  fi
  log "logs : ${used} Ko > ${LOGMAX} Ko -> $(du -sk /storage/logs | cut -f1) Ko"
fi

# 4. temporaires oubliés par une coupure
for f in /storage/.cache/*.tmp /storage/.config/*.tmp /storage/.config/retroarch/*.tmp* /storage/joypads/udev/*.tmp; do
  [ -f "$f" ] && rm -f "$f" && log "temporaire supprimé : $f"
done

[ "$fixed" -gt 0 ] && sync
exit 0
