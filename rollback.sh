#!/usr/bin/env bash
# No argument: list releases. With a name: point current at it.
set -euo pipefail
cd "${BASE_DIR:-$(cd "$(dirname "$0")" && pwd)}"
CUR=$(basename "$(readlink current 2>/dev/null || echo -)")
if [ $# -eq 0 ]; then
  echo "Releases (* = current):"
  for d in releases/*/; do
    [ -d "$d" ] || continue
    n=$(basename "$d")
    note=$(sed -n 's/^note *: //p' "$d/RELEASE" 2>/dev/null)
    printf '%s %s  %s\n' "$([ "$n" = "$CUR" ] && echo '*' || echo ' ')" "$n" "$note"
  done
  exit 0
fi
[ -d "releases/$1" ] || { echo "ERROR: releases/$1 does not exist" >&2; exit 1; }
ln -sfn "releases/$1" current
echo "current -> releases/$1 (was: $CUR)"
