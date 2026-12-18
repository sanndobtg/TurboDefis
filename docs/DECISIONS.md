# Journal des décisions

## 2026-12-18 — Lettres de combo : F G V B C X (et autres de `ALLOWED_LETTERS`)
Pourquoi : A Z Q W S D E P sont déjà pris par le déplacement, l'action et la pause.
Alternative écartée : réutiliser ces touches pour les combinaisons (conflits de jeu).

## 2026-12-18 — Un PC par joueur (réseau local futur, 10 joueurs)
Pourquoi : un seul clavier ne peut pas accueillir 10 joueurs ; les combos sont donc réservés à Clavier 1.
Alternative écartée : combos pour tous les claviers partagés sur une même machine.

## 2026-12-18 — Tests lancés depuis une scène (`tests/run_tests.tscn`)
Pourquoi : les autoloads (Settings, Audio, Session) ne sont chargés qu'avec une scène.
Alternative écartée : script `--script` seul, qui n'a pas accès aux autoloads.

## 2026-12-18 — Signal `power_used(player, power)` à 2 arguments
Pourquoi : les écouteurs (HUD, effets) savent qui a agi et avec quel pouvoir sans requête supplémentaire.
Alternative écartée : signal sans argument de pouvoir.

## 2026-12-18 — Plein écran Mac : ajuster l'image via le menu ⋮ de l'onglet Jeu de l'éditeur
Pourquoi : le problème venait de l'affichage à taille fixe de l'onglet Jeu intégré, pas du code du jeu.
Alternative écartée : contourner le plein écran dans le code.
