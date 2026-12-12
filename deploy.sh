#!/usr/bin/env bash
# Push the current release to a running Lakka M1 over SSH.
# Usage : ./deploy.sh <ip-du-M1> [--full]   (deploys the release pointed to by current)
set -euo pipefail

BASE="${BASE_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$BASE"
IP="" ; FULL=0
for a in "$@"; do
  case "$a" in
    --full) FULL=1 ;;
    --force) ;;  # kept for compatibility
    -*) echo "Unknown option: $a" >&2; exit 2 ;;
    *) IP="$a" ;;
  esac
done
[ -n "$IP" ] || { echo "Usage : $0 <ip-du-M1> [--full]" >&2; exit 2; }

[ -d current/storage ] || { echo "ERROR: no current release: run ./release.sh first" >&2; exit 1; }
REL=$(basename "$(readlink current)")
if [ -d .git ] && [ -n "$(git status --porcelain)" ]; then
  echo "Info: storage/ has changes not yet in a release (they will NOT be deployed)."
fi

mkdir -p logs
LOG="logs/deploy-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG") 2>&1
GITHASH=$(sed -n 's/^git *: //p' current/RELEASE 2>/dev/null || echo -)
echo "Deploying release $REL (git $GITHASH) to root@$IP (full=$FULL)"

PATHS=(.config playlists .cache/timezone joypads system themes wallpapers)
[ $FULL -eq 1 ] && PATHS+=(roms videos thumbnails)
EXIST=()
for p in "${PATHS[@]}"; do [ -e "current/storage/$p" ] && EXIST+=("$p"); done

SSH=(ssh -o ConnectTimeout=10 "root@$IP")
"${SSH[@]}" true || { echo "ERROR: cannot SSH to $IP" >&2; exit 1; }

echo "== Stopping RetroArch"
"${SSH[@]}" 'systemctl stop retroarch'
trap '"${SSH[@]}" "systemctl start retroarch" || true' EXIT

if "${SSH[@]}" 'command -v rsync >/dev/null'; then
  echo "== Copy (rsync)"
  ( cd current/storage && rsync -rltR --chmod=Du+w,Fu+w --info=stats1 "${EXIST[@]}" "root@$IP:/storage/" )
else
  echo "== Copy (tar)"
  tar -C current/storage --mode=u+w -cf - "${EXIST[@]}" | "${SSH[@]}" 'tar -C /storage -xf -'
fi
"${SSH[@]}" 'sync'

echo "== Starting RetroArch"
trap - EXIT
"${SSH[@]}" 'systemctl start retroarch'
echo "OK: release $REL deployed ($(printf '%s ' "${EXIST[@]}"))"
