# -*- coding: utf-8 -*-
# musique-touches.py : L = morceau précédent, R = morceau suivant, dans le menu.
# Lit en lecture seule toutes les manettes (/dev/input/event*, nom lu dans /sys) et écrit « prev » / « next » à la
# fin de /tmp/musique-menu.cmd. C'est musique-menu.sh qui décide : il ignore (et vide) ce fichier en jeu ou en démo.
# Manettes miadore (« Controller », 0079:0126) : boutons evdev 0x130..0x13c dans l'ordre des index RetroArch udev,
# L = index 4 = 0x134, R = index 5 = 0x135 (profil joypads/udev/Controller_0079_0126_miadore.cfg).
# Autres manettes : L = BTN_TL (0x136), R = BTN_TR (0x137), codes standard.
# Python 2.7 (Lakka) ou 3. Nouvelles manettes prises en compte toutes les 10 s.
import glob
import os
import select
import struct
import time

OUT = "/tmp/musique-menu.cmd"
FMT = "llHHi"
SZ = struct.calcsize(FMT)
EV_KEY = 1
# Boutons : fichier /storage/.config/musique-touches.conf contenant « l2r2 » -> L2 / R2 au lieu de L / R
# (miadore : L2 = index 6 = 0x136, R2 = index 7 = 0x137 ; autres manettes : BTN_TL2 / BTN_TR2).
try:
    MODE = open("/storage/.config/musique-touches.conf").read().strip().lower()
except (IOError, OSError):
    MODE = "lr"
if MODE == "l2r2":
    MIADORE = {0x136: "prev", 0x137: "next"}
    STANDARD = {0x138: "prev", 0x139: "next"}
else:
    MIADORE = {0x134: "prev", 0x135: "next"}
    STANDARD = {0x136: "prev", 0x137: "next"}


def name_of(ev):
    try:
        with open("/sys/class/input/%s/device/name" % os.path.basename(ev)) as f:
            return f.read().strip()
    except (IOError, OSError):
        return ""


def ids_of(ev):
    try:
        b = "/sys/class/input/%s/device/id/" % os.path.basename(ev)
        return open(b + "vendor").read().strip() + ":" + open(b + "product").read().strip()
    except (IOError, OSError):
        return ""


def keymap(ev):
    if ids_of(ev) == "0079:0126" or name_of(ev) == "Controller":
        return MIADORE
    return STANDARD


fds = {}            # fd -> (chemin, table des touches, tampon)
last_scan = 0
last_cmd = 0.0
while True:
    now = time.time()
    if now - last_scan >= 10:
        last_scan = now
        known = set(v[0] for v in fds.values())
        for ev in sorted(glob.glob("/dev/input/event*")):
            if ev in known:
                continue
            n = name_of(ev).lower()
            if not n or "axp" in n or "keyboard" in n or "ir" == n:
                continue
            try:
                fd = os.open(ev, os.O_RDONLY | os.O_NONBLOCK)
            except OSError:
                continue
            fds[fd] = (ev, keymap(ev), b"")
    if not fds:
        time.sleep(10)
        continue
    try:
        ready, _, _ = select.select(list(fds), [], [], 10)
    except (select.error, OSError, ValueError):
        ready = []
    for fd in ready:
        ev, km, buf = fds[fd]
        try:
            chunk = os.read(fd, SZ * 64)
        except OSError:
            chunk = b""
        if not chunk:                       # manette débranchée
            os.close(fd)
            del fds[fd]
            continue
        buf += chunk
        while len(buf) >= SZ:
            data, buf = buf[:SZ], buf[SZ:]
            _, _, typ, code, val = struct.unpack(FMT, data)
            if typ == EV_KEY and val == 1 and code in km and time.time() - last_cmd > 0.3:
                last_cmd = time.time()
                with open(OUT, "a") as o:
                    o.write(km[code] + "\n")
        fds[fd] = (ev, km, buf)
