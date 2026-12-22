# En français

Transformer un **Banana Pi M1** en console rétro hors ligne sous **Lakka** (build communautaire 3.7 publié par
asdf288, lien et SHA-256 dans [guide.md](guide.md#base-image)). Le dépôt ne contient que des scripts et de la configuration :
**aucune ROM ni aucun BIOS fourni**.

- **Écran noir** : les anciens builds sortent en 720p **50 Hz**, refusé par beaucoup d'écrans PC.
  `config/uEnv.txt` force le **720p60** (TV). Écran PC (DVI, ou VGA avec un adaptateur **actif**) : copier
  `uEnv-auto.txt` sur `uEnv.txt` (EDID, repli 1024x768). 1440x900 ne peut venir que de l'EDID.
- **Son** : jack + HDMI en même temps par défaut ; `son.sh jack`, `hdmi` ou `both` pour choisir (ou l'appli Réglages). Vérifiez aussi l'alimentation (5 V 2 A, câble court).
- **Démarrage rapide** : `make-wallpapers.py` → jeux dans `storage/roms/<système>/` → `make-playlists.py` →
  `./release.sh "note"` → `sudo ./flash-sd.sh /dev/sdX`.
- **Mises à jour** : `vim storage/…` → `./release.sh "note"` → `./deploy.sh <ip>` (M1 en réseau) ou reflash ;
  `./rollback.sh` pour revenir en arrière.
- **Heure** : pas de pile RTC → `fakeclock.sh` mémorise l'heure toutes les 5 min ; fuseau dans `storage/.cache/timezone`.
- **Appli Cocktails** : `storage/roms/bar`, 241 recettes avec leurs sources, tri selon ce qu'il y a au bar, quiz.
  Copier `examples/Bar.lpl` dans `storage/playlists/` pour avoir l'onglet « Bar ».
- **Looks** : 12 thèmes, `nouvel-an` par défaut (ou `flatux`), `theme.sh <nom>` sur la console.
- **Mode démo** (**validé sur le M1**, désactivé par défaut) : vidéos aléatoires avec le son après 5 min
  d'inactivité au menu ou dans l'appli Cocktails, retour au menu à la moindre touche (même manette non configurée ou clavier), partie abandonnée depuis 10 min : sauvegardée, fermée, puis reprise au prochain lancement. Le lecteur vidéo de
  RetroArch 1.9.14 se figeait après ~3 images sur ARM 32 bits (modulo signé dans `video_buffer.c`, quel que soit
  le codec) : `scripts/patch-retroarch-demo.sh` crée sur la console une copie corrigée (1 octet, SHA-256 vérifié)
  utilisée uniquement par la démo. Le même bug est présent de RetroArch 1.9.14 à 1.22.2 sur ARM 32 bits ; il est corrigé dans la version de développement de RetroArch (après 1.22.2). Le script ne vise que le binaire de cette image Lakka. Vidéos : `scripts/convert-videos.sh`, puis `touch /storage/.config/attract.enabled`.
- **Manettes plug and play** : `update-joypads.sh` ajoute les profils officiels manquants, des correctifs pour le
  noyau 3.4 (DS3/DS4/DualSense, puce DragonRise `0079:0011` en disposition SNES) et des profils tirés de
  SDL_GameControllerDB. Sur la console, `joyauto.sh` crée un profil SNES générique pour une manette inconnue et la
  fait reconnaître aussitôt ; 1re manette = joueur 1, 2e = joueur 2. Journal de diagnostic : `input.log`.
- **Look flatux** : `scripts/make-look-flatux.py <retroarch-assets>` puis `theme.sh flatux` (icônes flatux,
  fond par console).
- **Illustrations** : `scripts/fetch-thumbnails.py` télécharge jaquettes, écrans-titres et captures depuis
  libretro-thumbnails (512 px de large max), jaquette en vignette principale + capture.
- **Performances** : scripts sans fork dans leurs boucles (21 178 → 293 forks en 30 s avec une manette active).
- **Cœurs légers** : voir `docs/cores.md`.
