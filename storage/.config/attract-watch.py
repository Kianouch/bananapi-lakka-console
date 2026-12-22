# -*- coding: utf-8 -*-
# attract-watch.py — lit les événements d'UN périphérique d'entrée et ne compte comme « activité » que les vrais
# gestes : bouton/touche enfoncé (EV_KEY valeur 1) ou grand mouvement de croix/stick (saut d'axe >= 64, chapeau).
# Le bruit (petites variations d'axes, EV_MSC, EV_SYN) est ignoré : avant, il pouvait empêcher la démo de se lancer.
# Python 2.7 (celui de Lakka) ou 3. Usage : python attract-watch.py /dev/input/eventN /tmp/attract.activity
import os
import struct
import sys

dev, out = sys.argv[1], sys.argv[2]
FMT = "llHHi"                       # struct input_event (16 octets sur ARM 32 bits)
SZ = struct.calcsize(FMT)
EV_KEY, EV_ABS = 1, 3
prev = {}
last = -1


def real_input(typ, code, val):
    if typ == EV_KEY:
        return val == 1
    if typ == EV_ABS:
        if code in (16, 17):        # chapeau (croix numérique) : toute valeur non nulle
            return val != 0
        p = prev.get(code)
        prev[code] = val
        return p is not None and abs(val - p) >= 64
    return False


fd = os.open(dev, os.O_RDONLY)
buf = b""
while True:
    try:
        chunk = os.read(fd, SZ * 64)    # lecture directe (sans tampon stdio) : rend la main dès qu'un événement arrive
    except OSError:
        break                           # périphérique débranché
    if not chunk:
        break
    buf += chunk
    hit = False
    while len(buf) >= SZ:
        data, buf = buf[:SZ], buf[SZ:]
        _, _, typ, code, val = struct.unpack(FMT, data)
        if real_input(typ, code, val):
            hit = True
    if not hit:
        continue
    with open("/proc/uptime") as u:
        now = int(float(u.read().split()[0]))
    if now != last:                     # au plus une écriture par seconde
        last = now
        tmp = out + ".tmp"
        with open(tmp, "w") as o:
            o.write("%d\n" % now)
        os.rename(tmp, out)
