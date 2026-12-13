#!/usr/bin/env bash
# Freeze storage/ + config/uEnv.txt into releases/YYYY-MM-DD_HHMM/ and point current at it.
# Usage: ./release.sh "note"
set -euo pipefail

BASE="${BASE_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$BASE"
NOTE="${1:-}"
KEEP="${KEEP:-3}"   # number of releases kept (current's target is always kept)
NAME=$(date +%Y-%m-%d_%H%M)
DEST="releases/$NAME"
[ -e "$DEST" ] && { echo "ERROR: $DEST already exists (wait a minute)" >&2; exit 1; }
mkdir -p releases "$DEST/boot"

# CHANGELOG entry: files changed since the previous release
PREV=""
[ -L current ] && PREV=$(basename "$(readlink current)")
CHANGES=$(mktemp)
if [ -n "$PREV" ] && [ -d "releases/$PREV/storage" ]; then
  rsync -rlcn --delete --out-format='%n' storage/ "releases/$PREV/storage/" | grep -v '/$' > "$CHANGES" || true
  for f in config/uEnv*.txt; do
    cmp -s "$f" "releases/$PREV/boot/$(basename "$f")" || echo "boot/$(basename "$f")" >> "$CHANGES"
  done
else
  echo "(first release: everything)" > "$CHANGES"
fi

# Copy storage/: identical files are hardlinked to the current release,
# never to storage/ itself (editing storage/ never alters a release).
LINK=()
[ -d current/storage ] && LINK=(--link-dest="$BASE/current/storage/")
rsync -a --chmod=a-w "${LINK[@]}" storage/ "$DEST/storage/"
cp config/uEnv*.txt "$DEST/boot/"   # active uEnv.txt + uEnv-*.txt variants


if [ -f CHANGELOG.md ]; then
  {
    echo "## $NAME — ${NOTE:--}"
    echo
    n=$(wc -l < "$CHANGES")
    if [ "$n" -eq 0 ]; then echo "- no file changed"; else
      head -n 40 "$CHANGES" | sed 's/^/- /'
      [ "$n" -gt 40 ] && echo "- … and $((n-40)) more files"
    fi
    echo
  } > "$CHANGES.entry"
  awk -v f="$CHANGES.entry" '/^<!-- release.sh/ && !d {print; print ""; while ((getline l < f) > 0) print l; d=1; next} {print}' CHANGELOG.md > CHANGELOG.md.tmp && mv CHANGELOG.md.tmp CHANGELOG.md
fi
rm -f "$CHANGES" "$CHANGES.entry"

GITHASH="-"
if [ -d .git ]; then
  git add -A >/dev/null 2>&1 || true
  git diff --cached --quiet || git commit -qm "release $NAME${NOTE:+ : $NOTE}"
  GITHASH=$(git rev-parse --short HEAD)
fi

{
  echo "release : $NAME"
  echo "date    : $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "note    : ${NOTE:--}"
  echo "git     : $GITHASH"
  echo "taille  : $(du -sh "$DEST" | cut -f1) (apparent, hardlinks included)"
} > "$DEST/RELEASE"

chmod -R a-w "$DEST"
ln -sfn "releases/$NAME" current

# Pruning: keep the KEEP newest releases, never touch current's target
# shellcheck disable=SC2012  # dated names, no special characters
mapfile -t ALL < <(cd releases && ls -1d 20??-??-??_???? 2>/dev/null | sort)
CUR=$(basename "$(readlink current)")
for ((i = 0; i < ${#ALL[@]} - KEEP; i++)); do
  r=${ALL[$i]}
  [ "$r" = "$CUR" ] && continue
  if [ -z "$r" ] || [ ! -d "$BASE/releases/$r" ]; then continue; fi
  chmod -R u+w "$BASE/releases/$r" && rm -rf "${BASE:?}/releases/$r" && echo "pruned: releases/$r (KEEP=$KEEP)"
done
cat "$DEST/RELEASE"
echo "current -> releases/$NAME"
echo "Disk actually used by all releases: $(du -sh releases | cut -f1)"
