# Tâches : contrôles clavier et combinaisons de super pouvoirs

Voir `docs/SPEC.md`. Les numéros de critères (C1…C18) renvoient à la section « Critères d'acceptation ».

- [x] T1 [SIMPLE] Créer le lanceur de tests `tests/run_tests.gd` (extends SceneTree) : charge chaque `tests/test_*.gd`,
  appelle ses méthodes `test_*`, affiche OK/ÉCHEC par test, `quit(1)` si au moins un échec. Ajouter un test témoin
  `tests/test_smoke.gd`. — critère : `godot --headless --path . res://tests/run_tests.tscn` affiche le test témoin OK et sort avec le code 0.

- [x] T2 [SIMPLE] Créer `scripts/player/combo_detector.gd` (`ComboDetector`, constantes `MAX_GAP = 0.6`, `MAX_LENGTH = 4`,
  méthodes `push`, `completed`, `clear`) + `tests/test_combo_detector.gd`. — critère : C1 à C5 passent.

- [x] T3 [SIMPLE] Créer `scripts/powers/super_power.gd` (`SuperPower`) et `scripts/powers/power_catalog.gd` (`PowerCatalog.all()`,
  `PowerCatalog.find(id)`, constante `ALLOWED_LETTERS`), puis les 4 pouvoirs `rocket_power.gd`, `high_jump_power.gd`,
  `quake_power.gd`, `freeze_power.gd` selon la table de la SPEC + `tests/test_power_catalog.gd`. — critère : C6 et C7 passent.

- [ ] T4 [SIMPLE] Ajouter `power_requested(combo: String) -> bool` (retourne `false`, commentaire de doc) dans
  `scripts/player/player_controller.gd` + test. — critère : C8 passe.

- [ ] T5 [COMPLEXE] `KeyboardController` : paramètre `shared_keyboard` dans `_init`, flèches ajoutées au déplacement de `kb1`
  si non partagé, clé `"combos"` dans `SCHEMES`, lecture des lettres autorisées (front d'appui, lettres logiques) vers un
  `ComboDetector` avec `Time.get_ticks_msec() / 1000.0`, implémentation de `power_requested` (vide le tampon si reconnu) ;
  `ControllerFactory.create(device, skill, shared_keyboard := false)` ; `Game._spawn_players` calcule `shared_keyboard`.
  Fichiers : `scripts/player/keyboard_controller.gd`, `scripts/player/controller_factory.gd`, `scripts/game/game.gd`,
  `tests/test_keyboard_controller.gd`. — critère : C9 passe, C15 et C17 vérifiés à la main.

- [ ] T6 [SIMPLE] `Player` : `super_power`, `_power_cd`, signal `power_used`, activation dans `_physics_process` selon la règle 7
  (son : `Audio.play_varied("dash")` en attendant un son dédié) ; `Session.forced_power` et son affectation aux humains
  dans `Game._spawn_players` via `PowerCatalog.find`. Fichiers : `scripts/player/player.gd`, `scripts/autoload/session.gd`,
  `scripts/game/game.gd`, `tests/test_player_power.gd`. — critère : C10 à C14 passent, C16 vérifié à la main.

- [ ] T7 [SIMPLE] Aide : `KeyboardController.help_text(0)` mentionne « FLÈCHES ou ZQSD » ; menu pause : une ligne
  « SUPER POUVOIRS » listant `TITRE : COMBINAISON` depuis `PowerCatalog.all()` ; README : tableau des commandes,
  table des combinaisons, commande des tests, usage de `Session.forced_power`.
  Fichiers : `scripts/player/keyboard_controller.gd`, `scripts/ui/hud/pause_menu.gd`, `README.md`. — critère : C18 vérifié à la main.
