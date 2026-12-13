#!/bin/sh
# Lakka: run once at boot (oneshot service, before RetroArch). Never block.
[ -x /storage/.config/fakeclock.sh ] && /storage/.config/fakeclock.sh >/dev/null 2>&1 &
[ -x /storage/.config/attract.sh ] && /storage/.config/attract.sh >/dev/null 2>&1 &
[ -x /storage/.config/inputlog.sh ] && nice -n 10 /storage/.config/inputlog.sh >/dev/null 2>&1 &
[ -x /storage/.config/joyauto.sh ] && nice -n 5 /storage/.config/joyauto.sh >/dev/null 2>&1 &
exit 0
