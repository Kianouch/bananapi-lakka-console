#!/usr/bin/env bash
# Teste l'appli Cocktails avec le vrai RetroArch + Lutro de l'image Lakka, émulés (qemu-arm), sans écran.
# Usage : scripts/bar-test.sh <nom> <images> "<script autotest>" ["<contenu de bar.txt>"]
#   ex. : scripts/bar-test.sh menu 40 "" "rhum_blanc citron_vert menthe sucre eau_gazeuse glacons"
# Copie l'appli dans un dossier de test (la vraie n'est jamais modifiée), capture la dernière image dans previews/bar-<nom>.png
set -euo pipefail
BASE=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
# QEMU_TEST : dossier avec sysroot/ (partition SYSTEM de l'image Lakka, décompressée) et qemu/usr/bin/qemu-arm-static
Q=${QEMU_TEST:?définir QEMU_TEST (voir ce script)}
T=${BAR_TEST_DIR:-/tmp/bar-test}/$1
rm -rf "$T"; mkdir -p "$T/app" "$T/shots"
cp -r "$BASE/storage/roms/bar/." "$T/app/"
rm -f "$T/app/bar.txt" "$T/app/bar.bak"
printf '%s\n' "$3" | tr ';' '\n' > "$T/app/autotest.txt"
[ $# -ge 4 ] && printf '%s\n' $4 > "$T/app/bar.txt"
cat > "$T/ra.cfg" <<CFG
video_driver = "null"
audio_driver = "null"
input_driver = "null"
input_joypad_driver = "null"
config_save_on_exit = "false"
screenshot_directory = "$T/shots"
savefile_directory = "$T"
system_directory = "$T"
menu_driver = "rgui"
CFG
cd "$Q/sysroot"
timeout 600 "$Q/qemu/usr/bin/qemu-arm-static" -L . ./usr/bin/retroarch --config "$T/ra.cfg" -v \
  -L /usr/lib/libretro/lutro_libretro.so "$T/app/main.lua" --max-frames="$2" --max-frames-ss > "$T/ra.log" 2>&1 || true
shot=$(ls "$T"/shots/*.png 2>/dev/null | head -1 || true)
mkdir -p "$BASE/previews"
if [ -n "$shot" ]; then cp "$shot" "$BASE/previews/bar-$1.png"; echo "capture : previews/bar-$1.png"; else echo "PAS de capture"; fi
command grep -v '^\[INFO\]' "$T/ra.log" | command grep -v -i 'audio\|midi\|playlist' | head -20 || true
[ -f "$T/app/bar.txt" ] && echo "bar.txt : $(tr '\n' ' ' < "$T/app/bar.txt")"
true
