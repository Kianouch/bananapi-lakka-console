# -*- coding: utf-8 -*-
# Demande à RetroArch son état par ses commandes réseau (network_cmd_enable, port 55355, UDP local) et l'affiche :
# "CONTENTLESS" (menu, aucun jeu), "PLAYING ..." ou "PAUSED ..." (un jeu est chargé). Rien si pas de réponse en 1 s.
# Utilisé par attract.sh : /proc/PID/maps ne suffit pas, un cœur reste en mémoire après « Quitter le jeu ».
import socket, sys
port = int(sys.argv[1]) if len(sys.argv) > 1 else 55355
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.settimeout(1.0)
try:
    s.sendto(b"GET_STATUS", ("127.0.0.1", port))
    data = s.recv(4096).decode("utf-8", "replace").strip()
    if data.startswith("GET_STATUS "):
        data = data[len("GET_STATUS "):]
    sys.stdout.write(data + "\n")
except Exception:
    pass
