# Telecam Capture

Photos automatiques depuis la Storz Telecam DX II (carte AVerMedia C039) : un appui sur la pédale de gel = une photo, puis sélection, légendes et export PDF vers le dossier d'import Doctolib.

## Mises à jour sur plusieurs ordinateurs

Ce dépôt contient la dernière version du programme (`TelecamCapture.exe`) et son numéro de version (`version.txt`).

**Une seule fois par ordinateur** (Telecam Capture doit déjà être installé) : téléchargez ce dépôt (bouton vert *Code → Download ZIP*), décompressez-le et double-cliquez sur `ACTIVER_MISES_A_JOUR.bat`.

Ensuite, chaque lancement depuis le raccourci vérifie GitHub et installe la nouvelle version s'il y en a une (vérification de l'empreinte SHA-256). Sans Internet, le logiciel se lance normalement. La version précédente est gardée sous `TelecamCapture_precedent.exe`, et l'historique dans `mise-a-jour.log`.

## Historique

- 2026.12.18-2 : l'export PDF ne pose plus de question (ni « nom de patient absent », ni « nouvelle séance ») ; le résultat s'affiche dans la barre d'état.
- 2026.12.18-1 : recadrage sur l'image ronde corrigé quand le fond autour du cercle est gris (et non noir) ; le petit repère triangulaire n'élargit plus le cadre.
- 2026.12.16-1 : photos plus grandes dans le PDF (marges et espacements réduits).
