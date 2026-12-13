#!/bin/sh
# Change le look du menu Lakka. A lancer sur le M1 : /storage/.config/theme.sh <nom>
# Sans argument : liste les looks disponibles.
THEMES=${THEMES:-/storage/themes}
CFG=${CFG:-/storage/.config/retroarch/retroarch.cfg}
NORESTART=${NORESTART:-0}

if [ $# -eq 0 ]; then
  echo "Looks disponibles :"
  for f in "$THEMES"/*.cfg; do [ -e "$f" ] && echo "  $(basename "$f" .cfg)"; done
  echo "Usage : $0 <nom>"
  exit 0
fi
T="$THEMES/$1.cfg"
[ -f "$T" ] || { echo "Look inconnu : $1" >&2; exit 1; }
[ -f "$CFG" ] || { echo "Config introuvable : $CFG" >&2; exit 1; }

[ "$NORESTART" = 1 ] || systemctl stop retroarch

tmp="$CFG.tmp.$$"
cp "$CFG" "$tmp"
while IFS= read -r line; do
  case "$line" in ''|'#'*) continue ;; esac
  key=$(printf '%s' "$line" | sed 's/[[:space:]]*=.*//')
  if grep -q "^[[:space:]]*${key}[[:space:]]*=" "$tmp"; then
    awk -v k="$key" -v l="$line" '
      $0 ~ "^[[:space:]]*" k "[[:space:]]*=" { if (!done) { print l; done = 1 }; next }
      { print }' "$tmp" > "$tmp.2" && mv "$tmp.2" "$tmp"
  else
    printf '%s\n' "$line" >> "$tmp"
  fi
done < "$T"
mv "$tmp" "$CFG"
sync
echo "Look « $1 » appliqué."

[ "$NORESTART" = 1 ] || systemctl start retroarch
