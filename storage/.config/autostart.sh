#!/bin/sh
# Lakka : lancé une fois au boot (service oneshot, avant RetroArch). Ne jamais bloquer.
[ -x /storage/.config/garde.sh ] && /storage/.config/garde.sh >/dev/null 2>&1
[ -x /storage/.config/fakeclock.sh ] && /storage/.config/fakeclock.sh >/dev/null 2>&1 &
[ -x /storage/.config/health.sh ] && nice -n 10 /storage/.config/health.sh >/dev/null 2>&1 &
[ -x /storage/.config/reglages.sh ] && /storage/.config/reglages.sh early >/dev/null 2>&1
[ -x /storage/.config/son.sh ] && /storage/.config/son.sh boot >/dev/null 2>&1
[ -x /storage/.config/reglages.sh ] && /storage/.config/reglages.sh watch >/dev/null 2>&1 &
[ -x /storage/.config/musique-menu.sh ] && /storage/.config/musique-menu.sh >/dev/null 2>&1 &
[ -x /storage/.config/screen.sh ] && /storage/.config/screen.sh boot >/dev/null 2>&1 &
[ -x /storage/.config/attract.sh ] && /storage/.config/attract.sh >/dev/null 2>&1 &
[ -x /storage/.config/inputlog.sh ] && nice -n 10 /storage/.config/inputlog.sh >/dev/null 2>&1 &
[ -x /storage/.config/joyauto.sh ] && nice -n 5 /storage/.config/joyauto.sh >/dev/null 2>&1 &
[ -x /storage/.config/padcapture.sh ] && nice -n 5 /storage/.config/padcapture.sh >/dev/null 2>&1 &
exit 0
