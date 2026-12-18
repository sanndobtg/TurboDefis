# Contrôles clavier et combinaisons de super pouvoirs

## Objectif
Pouvoir jouer entièrement au clavier avec les flèches directionnelles (Clavier 1), et activer son super pouvoir
en tapant une suite de lettres propre à chaque pouvoir (ex. `FFGG`), avec un délai maximal entre deux touches.

## Constat sur l'existant
- `KeyboardController` a deux schémas : `kb1` (WASD/ZQSD physiques, Espace, E) et `kb2` (flèches, Ctrl / 0 pavé, Maj / . pavé).
  Le joueur solo (F6, lobby avec Espace) est `kb1` : il ne peut pas jouer aux flèches. `kb2` est peu adapté au Mac
  (pas de pavé numérique ; Ctrl + flèches = changement de bureau macOS).
- Aucun système de super pouvoir n'existe : il faut en créer le socle minimal (pouvoirs instantanés).
- Pas de framework de test : on ajoute un petit lanceur headless sans addon.
- Touches déjà prises : `P` et `Échap` (pause), Entrée (lobby), lettres physiques W A S D E (= Z Q S D E en AZERTY).

## Classes et interfaces

| Classe (fichier) | Responsabilité | Relations |
|---|---|---|
| `ComboDetector` (`scripts/player/combo_detector.gd`, RefCounted) | Mémorise les dernières lettres tapées avec leur instant ; dit si une combinaison vient d'être complétée. Logique pure, temps injecté (testable). | Utilisé par `KeyboardController` |
| `PlayerController` (modifié) | Nouvelle méthode `power_requested(combo: String) -> bool` (défaut `false`). | Manette et bot héritent du défaut |
| `KeyboardController` (modifié) | Schéma `kb1` : flèches en plus de WASD/ZQSD, sauf si le clavier est partagé avec `kb2`. Lit les lettres de combinaison (si le schéma l'autorise) et alimente un `ComboDetector`. | Possède un `ComboDetector` |
| `ControllerFactory` (modifié) | `create(device, skill, shared_keyboard := false)` transmet l'option au `KeyboardController`. | |
| `Game` (modifié) | Calcule `shared_keyboard` (les participants contiennent `kb1` ET `kb2`) ; assigne `Session.forced_power` aux joueurs humains si non vide. | |
| `SuperPower` (`scripts/powers/super_power.gd`, RefCounted) | Contrat d'un pouvoir : `get_id()`, `get_title()`, `get_description()`, `get_color()`, `get_combo() -> String`, `get_cooldown() -> float` (6.0 par défaut), `activate(player: Player) -> void`. Même style que `Modifier`. | Classe de base |
| `RocketPower`, `HighJumpPower`, `QuakePower`, `FreezePower` (`scripts/powers/*.gd`) | Un pouvoir instantané chacun (table ci-dessous). N'utilisent que l'API publique de `Player` (`velocity`, `forward()`, `knockback()`, `is_ghost`, groupe `players`). | Héritent de `SuperPower` |
| `PowerCatalog` (`scripts/powers/power_catalog.gd`) | `static all() -> Array[SuperPower]`, `static find(id: String) -> SuperPower` (null si inconnu). Même style que `ModifierCatalog`. | |
| `Player` (modifié) | `var super_power: SuperPower`, `signal power_used(player: Player, power: SuperPower)`, recharge `_power_cd`. Dans `_physics_process`, après l'action : si pouvoir, contrôle possible, pas fantôme, recharge à 0 et `controller.power_requested(super_power.get_combo())` → `activate`, recharge, signal, son. | |
| `Session` (modifié) | `var forced_power: String = ""` : outil de test, comme `forced_challenges` (en attendant l'attribution automatique). | |
| `tests/run_tests.gd` (Node, scène `tests/run_tests.tscn`) | Lanceur : exécute chaque `tests/test_*.gd`, affiche OK/ÉCHEC, code de sortie 1 si échec. Commande : `godot --headless --path . res://tests/run_tests.tscn`. | |

## Règles métier

1. **Clavier 1 (solo)** : déplacement = flèches OU WASD physiques (ZQSD en AZERTY), saut = Espace, action = E.
   Si la partie contient aussi `kb2`, les flèches sont retirées de `kb1` (sinon les deux joueurs bougeraient ensemble).
2. **Clavier 2** : inchangé.
3. **Lettres de combinaison** : lettres *logiques* (celles imprimées sur la touche, `Input.is_key_pressed(KEY_x)`),
   pour que « taper FFGG » fonctionne en AZERTY comme en QWERTY. Lettres autorisées : `B C F G H I J K L M N O R T U V X Y`
   (exclues : Z Q W A S D E = déplacement/action de `kb1` dans les deux dispositions, P = pause).
4. **Qui reçoit les combinaisons** : uniquement `kb1` (`"combos": true` dans son schéma, `false` pour `kb2`).
   Avec deux joueurs sur le même clavier, seul Clavier 1 peut lancer son pouvoir au clavier.
5. **Détection** (`ComboDetector`) :
   - `MAX_GAP := 0.6` s : si l'écart avec la lettre précédente dépasse 0,6 s, la saisie repart de zéro (la nouvelle lettre devient la 1re).
   - Le tampon garde au plus `MAX_LENGTH := 4` lettres (les plus récentes).
   - `push(letter: String, now: float)` ; `completed(combo: String) -> bool` vrai si le tampon se termine par `combo` ;
     `clear()` vide le tampon. Après une combinaison reconnue, le contrôleur vide le tampon (pas de double déclenchement).
   - Une touche maintenue ne compte qu'une fois (détection du front d'appui dans `poll`).
   - Plusieurs lettres appuyées dans la même frame : ajoutées dans l'ordre alphabétique (cas rare, accepté).
6. **`power_requested(combo)`** côté clavier : vrai pendant la frame où la dernière lettre de `combo` est tapée dans les délais ;
   faux si `combo` est vide ou si le schéma n'a pas `combos`.
7. **Activation** (`Player`) : impossible si `frozen`, étourdi, fantôme, sans pouvoir ou en recharge.
   Une combinaison tapée pendant ces états est perdue (pas mise en attente). Recharge = `super_power.get_cooldown()`.
8. **Pouvoirs proposés** (tous instantanés, combinaisons toutes différentes, 4 lettres, 2 lettres distinctes) :

| id | Titre | Combinaison | Effet |
|---|---|---|---|
| `fusee` | FUSÉE | `F F G G` | Ruée vers l'avant : vitesse horizontale = `forward() * 22`, `velocity.y = max(velocity.y, 2)` |
| `super_bond` | SUPER BOND | `V V B B` | `velocity.y = Player.JUMP_VELOCITY * 1.7` |
| `seisme` | SÉISME | `C X C X` | Repousse les joueurs non fantômes à moins de 4 m : `knockback(dir, 8.0, 3.0, 0.4)` |
| `gel` | GEL | `G F G F` | Immobilise les joueurs non fantômes à moins de 5 m : `knockback(dir, 0.0, 0.0, 1.2)` |

   (« SÉISME » et non « ONDE DE CHOC » : ce nom est déjà celui de l'action des fantômes.)
9. **Aide** : `KeyboardController.help_text(0)` mentionne les flèches ; le menu pause affiche la liste « pouvoir : combinaison »
   issue de `PowerCatalog.all()` ; le README est mis à jour (tableau des commandes + table des combinaisons).

## Critères d'acceptation

Automatisés (`tests/`) :
1. `ComboDetector` : `F,F,G,G` tapés à 0,2 s d'intervalle → `completed("FFGG")` vrai.
2. `ComboDetector` : écart de 0,7 s entre la 2e et la 3e lettre → `completed("FFGG")` faux.
3. `ComboDetector` : après un écart trop long, une nouvelle suite complète dans les délais est reconnue.
4. `ComboDetector` : `X,F,F,G,G` → `completed("FFGG")` vrai (préfixe parasite ignoré) ; `FFG` seul → faux.
5. `ComboDetector` : après `clear()`, `completed("FFGG")` faux.
6. `PowerCatalog.all()` : 4 pouvoirs, ids uniques, combinaisons uniques, chaque combinaison fait 4 lettres prises dans la liste autorisée.
7. `PowerCatalog.find("gel")` renvoie le pouvoir GEL ; `find("inconnu")` renvoie `null`.
8. `PlayerController.new().power_requested("FFGG")` est faux (manette et bot ne déclenchent rien).
9. `KeyboardController` : `kb1` non partagé a les flèches dans ses touches de déplacement ; `kb1` partagé ne les a pas ; `kb2` a `combos = false`.
10. `Player` avec un faux contrôleur qui renvoie `power_requested = true` et `super_power = SUPER BOND` : après une frame physique, `velocity.y > JUMP_VELOCITY` et `power_used` émis une fois.
11. Même joueur, frame suivante : pas de 2e activation (recharge en cours).
12. Même joueur avec `frozen = true` ou `is_ghost = true` : aucune activation.
13. GEL : un autre joueur à 3 m est étourdi (`can_control()` faux) ; un joueur à 8 m ne l'est pas.
14. SÉISME : un autre joueur à 3 m reçoit une vitesse qui l'éloigne ; un fantôme à 3 m n'est pas touché.

Manuels (dans Godot, F6 sur `scenes/game.tscn`, `Session.forced_power = "fusee"`) :
15. Le joueur se déplace aux flèches, saute avec Espace, dashe avec E (Mac et Linux, AZERTY et QWERTY).
16. Taper `F F G G` rapidement déclenche la FUSÉE ; la même suite tapée lentement (> 0,6 s entre deux lettres) ne fait rien.
17. Lobby avec Clavier 1 + Clavier 2 : les flèches ne déplacent que Clavier 2.
18. Le menu pause affiche les 4 pouvoirs et leurs combinaisons.

## Hors périmètre
- Attribution automatique des pouvoirs en début de partie et message « le super pouvoir X t'a été attribué »
  (`Session.forced_power` sert uniquement aux tests en attendant).
- Animations / effets visuels d'activation (le signal `power_used` est prévu pour s'y brancher).
- Pouvoirs à durée (bouclier, turbo…), utilisation des pouvoirs par les bots, combinaisons à la manette.
- Réseau, visuels des arènes et des personnages, nouvelles épreuves.
- Personnalisation des touches par l'utilisateur.
