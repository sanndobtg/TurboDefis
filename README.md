# TurboDéfis

**Party game 3D d'arcade, de 2 à 10 joueurs.** Toutes les 10 secondes, une nouvelle épreuve commence :
trouver une zone sûre, rejouer une séquence, sauter au-dessus d'une onde de choc, voler un noyau…
Chaque erreur coûte une vie (ou des points). Les épreuves sont courtes, imprévisibles et s'enchaînent sans pause.

Projet **Godot 4** (GDScript), design repris de la maquette Figma (menu de présentation + HUD de la démo).

---

## 1. Installer et démarrer (5 minutes)

### Étape 1 — Installer Godot
1. Va sur **https://godotengine.org/download**
2. Télécharge **Godot Engine 4.7** (version **Standard**, pas « .NET »). Toute version **4.5 ou plus récente** convient.
3. Godot ne s'installe pas : décompresse l'archive et lance directement l'exécutable
   (`Godot_v4.x-stable_win64.exe` sous Windows).

### Étape 2 — Ouvrir le projet
1. Décompresse `TurboDefis.zip` où tu veux (ex. `Documents/TurboDefis`).
2. Dans le gestionnaire de projets de Godot, clique sur **Importer**.
3. Sélectionne le fichier **`project.godot`** du dossier, puis **Importer et modifier**.
4. Au premier lancement, Godot importe les polices, les sons et l'image (barre de progression, ~30 s).

### Étape 3 — Jouer
- Appuie sur **F5** (ou le bouton ▶ en haut à droite de l'éditeur).
- Menu → **JOUER** → dans le lobby, chaque joueur appuie sur sa touche **SAUT** pour rejoindre
  → ajoute des bots si besoin → **ENTRÉE** (ou START à la manette) pour lancer.

> Astuce : pour tester directement une partie sans passer par le menu, ouvre `scenes/game.tscn` et appuie sur **F6**
> (1 joueur au clavier + 5 bots).

---

## 2. Commandes

| Périphérique | Déplacement | Saut | Action (dash / bousculer) |
|---|---|---|---|
| **Clavier 1** | Flèches ou Z Q S D (W A S D en QWERTY) | Espace | E |
| **Clavier 2** | Flèches | Ctrl droit ou 0 du pavé numérique | Maj droite ou « . » du pavé |
| **Manette** (jusqu'à 8) | Stick gauche ou croix | A | X, B ou RB |

- **Pause** : Échap, P ou Start.
- Le bouton **ACTION** fait un *dash* qui bouscule les autres (utile pour voler un noyau, éjecter un rival…).
  Certaines épreuves l'utilisent autrement (ex. *Feu vert* : il faut appuyer au bon moment).
- Les joueurs **éliminés** deviennent des **fantômes** : ACTION déclenche une petite onde qui perturbe les vivants.
- Dans le **lobby** : SAUT = rejoindre, ACTION = quitter, ENTRÉE/START = lancer, ÉCHAP = retour.
- Les touches clavier sont « physiques » : le jeu s'adapte tout seul à un clavier AZERTY.

### Super pouvoirs (Clavier 1)
Tape les lettres de la combinaison (0,6 s maximum entre deux lettres) :

| Pouvoir | Combinaison |
|---|---|
| FUSÉE | F F G G |
| SUPER BOND | V V B B |
| SÉISME | C X C X |
| GEL | G F G F |

Pour tester un pouvoir : dans `scripts/autoload/session.gd`, mets par exemple `var forced_power: String = "fusee"`
(id du `PowerCatalog`), il est alors donné à tous les humains.

Tests : `godot --headless --path . res://tests/run_tests.tscn`

---

## 3. Contenu du jeu

### 4 modes
| Mode | Règles |
|---|---|
| **Dernier en jeu** | 3 vies, 12 manches puis une finale en mort subite. Le dernier debout gagne. |
| **Par équipes** | 2 à 5 équipes partagent 5 vies. Chaque erreur coûte une vie à toute l'équipe. |
| **Score Attack** | 20 défis, personne n'est éliminé : +400 par réussite, −150 par erreur. |
| **Chaos** | Comme *Dernier en jeu*, mais chaque défi reçoit 1 ou 2 modificateurs. |

Règle de fair-play : si **tout le monde** rate le même défi, personne ne perd de vie.

### 17 épreuves, 6 familles
| Famille | Épreuves |
|---|---|
| **BOUGE !** (mouvement) | Zone sûre · Chaises musicales · Course à la balise |
| **VISE !** (précision) | Symbole zéro (trouve l'intrus) · Bon symbole · Feu vert |
| **MÉMORISE !** (mémoire) | Signal perdu (séquence lumineuse) · Couleur fantôme |
| **SURVIS !** (réflexe) | Onde de choc · Le moulin · Coup de marteau · Sol en fusion |
| **VOLE !** (duel) | Prise hostile (vol de noyau) · Patate chaude · Bousculade |
| **COOPÈRE !** (équipe) | Duo obligatoire · Tous ensemble |

Chaque épreuve se tire avec des variantes aléatoires (couleurs, nombre de zones, vitesse, motif de la lave,
symbole retourné, zones qui rétrécissent ou s'échangent…), donc deux parties ne se ressemblent jamais.

### 7 modificateurs
Gravité lunaire · Turbo · Patinoire · Miroir (commandes inversées) · Brouillard · Tempête (vent) · Nuit noire.

### Étoile ×2
Parfois une étoile dorée apparaît près du bord : l'attraper **double les points** du défi… au risque de tomber.

### Le cycle de 10 secondes
```
  0 ───── 1,5 s ─────────────── 8,5 s ───── 10 s
  │ ANNONCE    │      JEU (7 s)     │ RÉSULTAT │ → défi suivant
  │ titre +    │ dangers actifs,    │ +400 /   │
  │ décor      │ chrono qui défile  │ -1 vie   │
```

---

## 4. Architecture du code

Tout est en GDScript, dans `scripts/`. Les scènes (`scenes/*.tscn`) sont minimales : chaque écran se construit en code,
ce qui rend chaque élément lisible et modifiable depuis un seul fichier.

```
                    ┌──────────────┐
                    │    Game      │  assemble tout (scenes/game.tscn)
                    └──────┬───────┘
       ┌──────────┬────────┼─────────────┬───────────┐
       ▼          ▼        ▼             ▼           ▼
    Arena     CameraRig  Player ×N   MatchDirector   Hud
  (décor 3D)  (caméra)   (perso)    (cycle 10 s)   (interface)
                           │             │   ▲ signaux
                 PlayerController        │   └────────────
              ┌────────┼──────────┐      ├──► GameMode   (règles : Survie, Score…)
        Keyboard   Gamepad    Bot        ├──► Challenge  (l'épreuve en cours)
                               │         └──► Modifier   (Turbo, Patinoire…)
                               └── demande un BotGoal à l'épreuve
```

| Dossier | Rôle |
|---|---|
| `autoload/` | Singletons : `Settings` (réglages), `Audio` (sons), `Session` (config de la partie) |
| `core/` | Outils partagés : couleurs (`Palette`), formes 2D/3D (`Shapes`), matériaux, meshes |
| `player/` | Le personnage (`Player`), son modèle animé (`PlayerVisual`), les contrôleurs et l'IA |
| `arena/` | Le monde « Îles Pop », les plateformes réutilisables (`Pad`), l'étoile bonus |
| `challenges/` | La classe de base `Challenge`, les 17 épreuves, le catalogue et le « paquet de cartes » |
| `modes/` | Les 4 modes de jeu (patron *Stratégie*) |
| `modifiers/` | Les 7 modificateurs |
| `game/` | `Game`, `MatchDirector`, caméra, effets visuels (`Fx`) |
| `ui/` | Thème graphique, HUD, menu de présentation, lobby, widgets |

**Principes SOLID appliqués simplement :**
- *Responsabilité unique* : le `MatchDirector` gère le temps, le `GameMode` les règles, le `Hud` l'affichage.
- *Ouvert/fermé* : ajouter une épreuve, un mode ou un modificateur = **ajouter une classe**, sans toucher au reste.
- *Substitution* : clavier, manette et bot sont interchangeables (`PlayerController`).
- *Inversion des dépendances* : les épreuves ne connaissent que `ChallengeContext` ; le HUD n'écoute que des signaux.

### Ajouter une épreuve (exemple)
1. Crée `scripts/challenges/mon_epreuve_challenge.gd` :
```gdscript
class_name MonEpreuveChallenge
extends Challenge

var zone: Pad

func setup() -> void:            # pendant l'annonce : on pose le décor
	zone = spawn_pad(Vector3.ZERO, 2.0, Palette.GREEN)

func evaluate(p: Player) -> bool: # à la fin : qui a réussi ?
	return zone.contains(p.global_position)

func get_bot_goal(p: Player) -> BotGoal:  # ce que font les bots
	return BotGoal.at(zone.global_position)
```
2. Ajoute une ligne dans `ChallengeCatalog.entries()` :
```gdscript
_entry("mon_epreuve", "MON ÉPREUVE", Family.MOUVEMENT, MonEpreuveChallenge, "Va au centre !"),
```
C'est tout : elle apparaît dans le tirage, dans la file d'attente du HUD et dans la page « Les défis » du menu.

**Tester une épreuve précise** : dans `scripts/autoload/session.gd`, mets par exemple
`var forced_challenges: Array[String] = ["le_moulin"]` puis lance une partie.

---

## 5. Créer un exécutable (.exe)
1. Dans Godot : **Éditeur → Gérer les modèles d'exportation → Télécharger et installer**.
2. **Projet → Exporter… → Ajouter… → Windows Desktop** (ou Linux / macOS).
3. **Exporter le projet** → choisis un dossier → tu obtiens `TurboDefis.exe` (+ un `.pck`).

---

## 6. Dépannage
| Problème | Solution |
|---|---|
| Message « Vulkan » / écran noir sur un vieux PC | Menu **Projet → Paramètres du projet → Rendu → Moteur de rendu** : choisis **Compatibilité**, puis relance. |
| Le jeu rame | Menu ⚙ (réglages) → décoche « Graphismes haute qualité » (désactive SSAO et bloom). |
| Manette non détectée | Branche-la **avant** de lancer le jeu, puis appuie sur A dans le lobby. |
| Avertissements jaunes dans la console | Sans gravité (variables non typées…), le jeu fonctionne. |

---

## 7. Régénérer les sons
Tous les effets et musiques sont **synthétisés** (aucun droit d'auteur) par `tools/generate_audio.py` :
```bash
pip install numpy
python tools/generate_audio.py
```

## 8. Crédits
- Polices **Fredoka** et **Nunito** — SIL Open Font License (voir `assets/fonts/`).
- Image d'illustration du menu : maquette Figma fournie avec le projet (`assets/textures/arena.png`).
- Personnages, arène, effets, sons et musiques : générés par le code du projet.
