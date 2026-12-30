# 🏛️ ROADMAP - Gorgon's Debt (Clone Kickle Cubicle)

Ce document répertorie l'ensemble des tâches nécessaires pour réaliser un **clone complet et fidèle de Kickle Cubicle** avec le thème mythologique grec et la direction artistique moderne (façon *Wonder Boy: The Dragon's Trap*).

Les tâches sont ordonnées par priorité et dépendance technique afin d'être **implémentées l'une après l'autre**.

---

## 📌 Légende d'état
- [ ] ⏳ À faire
- [x] ✅ Terminé
- [🔄] En cours

---

## 🧱 PHASE 1 : Mécaniques Fondamentales & Gameplay Core

- [x] **TASK-1.1 : Écrasement d'ennemis par blocs glissants**
  - Lorsqu'un bloc de pierre glisse à grande vitesse, s'il percute un ennemi (pétrifié ou vivant), il doit l'écraser instantanément.
  - Déclenche un son d'écrasement, des particules de pierre et octroie +200 points.
  - Le bloc continue sa course s'il a encore de la distance, ou s'arrête selon les règles d'impact.

- [x] **TASK-1.2 : Destruction de statue pétrifiée par tir direct (Shatter)**
  - Tirer un rayon de pétrification sur une statue déjà pétrifiée doit la briser en morceaux de pierre.
  - Permet d'éviter de se coincer soi-même dans un passage étroit sans perdre de vie.

- [x] **TASK-1.3 : Destruction des piliers créés par un tir**
  - Tirer sur un pilier de pierre créé par le joueur (Shift) doit le détruire instantanément.
  - Permet de créer un arrêt temporaire pour un bloc puis de libérer le passage.

- [x] **TASK-1.4 : Nids d'ennemis / Générateurs (Spawn Holes)**
  - Implémentation des trous de réapparition d'ennemis fixes sur la carte.
  - Fait apparaître un nouvel ennemi à intervalle régulier (ex: toutes les 6 secondes) si l'ennemi précédent a été détruit.
  - Évite les situations de blocage définitif (*soft-lock*) où le joueur gaspille un bloc sans pouvoir créer de pont.

- [x] **TASK-1.5 : Recommencer rapidement le niveau (Quick Retry)**
  - Touche dédiée (ex: touche `R` ou action `restart_level`).
  - Déclenche la mort du joueur avec décompte d'une vie et redémarre le niveau sans passer par le Game Over.

- [x] **TASK-1.6 : Minuteur de niveau (Time Limit) & Pénalité**
  - Ajout d'un chronomètre visible dans le HUD (ex: 60 à 120s selon le niveau).
  - À 0s : déclenchement d'une pénalité (mort immédiate ou apparition d'un ennemi punitif invincible).
  - À la victoire : conversion du temps restant en points bonus.

---

## 🌀 PHASE 2 : Tuiles & Obstacles Spéciaux des Puzzles

- [x] **TASK-2.1 : Ressorts / Rebondisseurs (Springs)**
  - Tuile fixe avec direction (Haut, Bas, Gauche, Droite).
  - Renvoie le joueur ou tout bloc glissant en sens inverse ou vers la direction du ressort avec animation de compression.

- [x] **TASK-2.2 : Tourniquets / Pivots à 90° (Rotators / Flippers)**
  - Tuile qui dévie les blocs glissants à angle droit (ex: bloc allant vers la droite dévié vers le bas).
  - Essentiel pour contourner les murs dans les niveaux avancés.

- [x] **TASK-2.3 : Trous de ver / Téléporteurs (Warp Holes)**
  - Paires de tuiles vortex liées par identifiant (A1 ↔ A2, B1 ↔ B2).
  - Téléporte le joueur ou le bloc glissant à l'autre extrémité de la paire en conservant la direction.

- [x] **TASK-2.4 : Sol glissant (Marbre poli / Glace)**
  - Type de tuile `SLIPPERY_TILE`.
  - Quand le joueur marche dessus, il glisse en ligne droite sans pouvoir changer de direction jusqu'à atteindre un sol normal ou un obstacle.

- [x] **TASK-2.5 : Portes / Barrières à sens unique (One-Way Gates)**
  - Tuile franchissable uniquement dans une direction spécifique (indiquée par une flèche gravée dans la pierre).

- [x] **TASK-2.6 : Tapis roulants antiques (Conveyor Belts)**
  - Bandes automatiques qui déplacent automatiquement le joueur et redirigent les blocs glissants dans une direction donnée.

---

## 👾 PHASE 3 : Bestiaire Mythologique Complété

- [x] **TASK-3.1 : Ennemi raseur de murs (Max / Sparky)**
  - Ennemi qui longe strictement les bords de murs et le contour de la pièce à grande vitesse.
  - Thème : *Scarabée antique / Automate d'Héphaïstos*.
  - Implémentation : Automate d'Héphaïstos rapide, suit les bordures praticables avec règle main-droite; ajouté au niveau 1.

- [x] **TASK-3.2 : Ennemi sauteur / écrasant (Thumper / Puffer)**
  - Saute périodiquement jusqu'à 2 cases pour tenter d'écraser le joueur à l'atterrissage.
  - Peut être pétrifié pendant le saut; l'atterrissage sur le joueur consomme une vie.
  - Thème : *Minotaure bondissant*.

- [x] **TASK-3.3 : Ennemi voleur de ponts / aquatique agressif (Pusher)**
  - Nage dans l'eau vers pont proche et dissout un pont non occupé après une courte attaque; ne détruit jamais pont sous le joueur.
  - Thème : *Créature marine de Poséidon*.

- [x] **TASK-3.4 : Ombre fantomatique d'Hadès (Boo-like)**
  - N'avance vers le joueur que lorsque celui-ci lui tourne le dos.
  - Se fige automatiquement dès que le joueur la regarde en face sur même rangée/colonne.
  - Thème : *Ombre des Enfers*; ajoutée au niveau 1.

- [x] **TASK-3.5 : Créature de braise ignée (Fire Monster)**
  - Ennemi de feu immunisé au regard pétrifiant.
  - Fait fondre les statues de pierre adjacentes au sol; ne détruit ni ennemis vivants ni statues éloignées.
  - Thème : *Élémentaire de lave du Tartare*; ajouté au niveau 1.

---

## 👑 PHASE 4 : Combats de Boss de Fin de Monde

- [x] **TASK-4.1 : Système & Arène de Boss**
  - Architecture commune : boss à PV, insensible au regard, arène fermée jusqu’à victoire, sortie déverrouillée ensuite.
  - Le boss invoque des sbires dans l’arène; un sbire pétrifié qui le percute en glissant inflige un PV.
  - Fixture d’intégration d’arène disponible en Monde 1, niveaux 16–17; boss spécifique et patterns par tâche suivante.

- [x] **TASK-4.2 : Boss Monde 1 - Le Cyclope Polyphème**
  - Patterns alternés et télégraphiés : frappe du pied sur position joueur, lancer de rocher sur case anticipée.
  - 3 PV; arène d’essai accessible aux niveaux 16–17 du Monde 1.
  - Boss instancié via `CyclopsBoss`; rocher parabolique et avertissement visuel par case.

- [x] **TASK-4.3 : Boss Monde 2 - L'Hydre de Lerne**
  - Patterns alternés télégraphiés : crachat acide ciblant case anticipée, balayage horizontal/vertical de l’arène.
  - 4 PV; arène d’essai en Monde 2 niveau 17 avec sbires aquatiques Zapper.

- [x] **TASK-4.4 : Boss Monde 3 - La Chimère**
  - Attaques télégraphiées alternées : souffle de flammes en ligne et charge rapide dans une voie de l’arène.
  - 5 PV; fixture boss accessible en Monde 3 niveau 17 avec sbires élémentaires de feu.

- [x] **TASK-4.5 : Boss Monde 4 - Méduse la Gorgone Originelle**
  - Patterns télégraphiés : regard sur héros, téléportation derrière lui, invocation de serpents au sol.
  - 6 PV; phase deux à mi-vie, avec attaques plus rapides et zone de serpents élargie.
  - Arène finale accessible en Monde 4, niveau 17.

---

## 🗺️ PHASE 5 : Structure des Mondes, Niveaux & Sauvegarde

- [x] **TASK-5.1 : Format de fichier et chargeur de niveaux JSON / Resources**
  - Schéma JSON, validation, conversion `LevelData` et fallback legacy implémentés; tuiles spéciales et boss pris en charge.
  - `res://Data/Levels/world_1_level_1.json` sert de niveau source; les autres niveaux migreront avec TASK-5.2 à TASK-5.6.

- [x] **TASK-5.2 : Monde 1 (Jardins / Îles) : 20 niveaux**
  - 15 niveaux de puzzle (Garden Land A à O) transcrits au format JSON dans `Data/Levels/world_1_level_1.json` à `world_1_level_15.json` avec difficulté croissante.
  - **Structure décidée : 20 niveaux par monde, boss compris** (`Constants.LEVELS_PER_WORLD`, `Constants.BOSS_LEVEL`). Le boss est le niveau 20; l'arène du Cyclope Polyphème y est branchée. Les niveaux 16 à 19 du monde 1 restent à écrire.
  - Tous les niveaux validés via tests automatisés et test d'intégration.

### 🧱 Contenu des mondes (19 puzzles + 1 boss chacun)
Progression voulue : le **monde 1** reste facile et enseigne les bases (regard, pousser, ponts, ressorts, rotateurs, tapis, portes à sens unique, téléporteurs); **à partir du monde 2**, la complexité monte avec les miroirs, les interrupteurs/portes et les marteaux.
- [x] **TASK-5.2b : Monde 1, niveaux 16 à 19** *(sans mécanique avancée)*
  - 16 « Stepping Stones » (trois îles en ligne, ponts de statues), 17 « Marble Shore » (sol glissant), 18 « Belt Line » (tapis roulant), 19 « Last Garden » (vortex et bloc poussable). Aucun miroir, interrupteur, porte ni marteau.
  - Tests étendus aux niveaux 1 à 19 (validation JSON, solveur, intégration). Validation : 83/83 tests, `world1_json_integration_runner` OK; le solveur prouve les 19 puzzles faisables.
- [x] **TASK-5.3 : Monde 2 (Enfers d'Hadès) : 19 niveaux + Hydre (niveau 20)**
  - 19 puzzles `Data/Levels/world_2_level_1.json` à `19`, niveau 20 = arène de l'Hydre (inchangée). Les mécaniques arrivent une par une : 1-3 rappels du monde 1, **4-5 portes et plaques**, **6 marteau**, **7-9 miroirs** (arrêtent un bloc sous la bonne colonne), 10-15 chaînes marteau/plaque/porte et statue sur plaque, 16-19 niveaux de synthèse avec oiseau, bête de feu, bloc, marteau, porte.
  - Source des niveaux : `Tools/world2_maps.py` (cartes ASCII) + `Tools/level_builder.py`; relancer `python Tools/world2_maps.py` régénère les 19 fichiers.
  - `Tools/solve_levels.gd` : `godot --headless --path . --script res://Tools/solve_levels.gd -- 2 1 19` résout chaque niveau avec les vraies règles, affiche le nombre d'actions et les alertes du vérificateur, et signale les mécanismes inutiles (« doors are not needed », etc.). Tous les niveaux : solvable, aucune alerte (~1 min en tout).
  - Test : `test_world_2_levels_are_valid_and_introduce_mechanisms` (chargement, vérificateur, ordre d'arrivée des mécaniques, niveau 20 = Hydre); `world1_json_integration_runner` charge maintenant les mondes 1 et 2. Validation : 85/85 tests.
  - Limites connues : les niveaux à blocs n'ont volontairement aucun ennemi qui marche (le solveur lui ferait fabriquer des statues gratuites et masquerait une énigme cassée); la difficulté d'un niveau est son nombre d'actions minimal (1 à 5), pas mesurée sur un joueur réel; dans les niveaux 7, 8, 9 et 17 le miroir ne sert que de mur qui arrête un bloc (le solveur note « mirrors only act as walls »); aux niveaux 12 et 13 le miroir doit vraiment plier le regard (remplacé par un mur, le niveau n'est plus faisable). Le solveur n'a pas de contrôle « miroir inutile » fiable : retirer le miroir laisse une case où le héros peut se tenir.
- [x] **TASK-5.4 : Monde 3 (Mont Olympe) : 19 niveaux + Chimère (niveau 20)**
  - 19 puzzles `Data/Levels/world_3_level_1.json` à `19`, niveau 20 = arène de la Chimère (inchangée). Thème : ressorts, rotateurs, tapis et téléporteurs envoient des **blocs** là où le héros ne peut pas les pousser. 1 ressort, 2 rotateurs, 3 tapis, 4 téléporteur, 5 porte à sens unique, 6-9 enchaînements (ressort + rotateur, bloc sur plaque, deux ressorts, rotateur vers plaque et porte), 10-14 marteau, miroir, oiseau, double plaque, plaque dans une fosse scellée, 15-19 synthèse avec oiseau et bête de feu.
  - Chaque rivière est une seule case d'eau dans un mur : seul le mécanisme prévu amène le bloc jusque-là. Le solveur prouve que ces niveaux ne se finissent pas sans lui (`springs are not needed` n'apparaît plus).
  - Source : `Tools/world3_maps.py` (+ `level_builder.py`, qui gère maintenant rotateurs et portes à sens unique). `Tools/solve_world.ps1 -World 3 -First 1 -Last 19` résout chaque niveau dans son propre processus Godot avec délai limite (un niveau trop grand ne bloque plus tout le lot). Tous solvables, aucune alerte.
  - Test : `test_world_3_levels_are_valid_and_use_springs_and_rotators` (chargement, vérificateur, ordre d'arrivée des mécaniques, niveau 20 = Chimère); l'intégration charge les mondes 1 à 3. Validation : 86/86 tests.
  - Limites : au niveau 11 le miroir ne sert que de mur; les portes à sens unique ne sont pas contrôlées par le solveur (elles ne font que restreindre le héros); difficulté = nombre d'actions minimal (1 à 3), non mesurée sur un joueur; le seul ennemi qui marche est le noggle scellé dans la fosse du niveau 14, les autres ennemis (oiseau, bête de feu, niveaux 12, 15, 17, 18) ne fabriquent pas de statue utile au solveur, donc ne masquent aucune énigme.
- [x] **TASK-5.5a : Niveaux de taille libre avec défilement (infrastructure du monde 4)**
  - Le JSON accepte `cols` et `rows` (3 à 200, défaut 16 x 15, donc les 57 niveaux existants sont inchangés). `GridManager.resize()` donne à la grille la taille du niveau; le chargeur, le vérificateur, le solveur (codage des cases avec la largeur du niveau) et l'éditeur lisent cette taille.
  - `Scenes/level_camera.gd` (`LevelCamera`) : la caméra suit le héros et s'arrête aux bords du niveau. Un axe qui tient dans l'écran n'est pas défilé (vue centrée et marges décoratives comme avant); un niveau plus large que l'écran cache les marges. `tile_art_layer.gd` ne dessine que les cases visibles.
  - Éditeur : champs Largeur / Hauteur + « Appliquer la taille » (agrandir garde les cases, ajoute du sol; réduire coupe et retire les éléments hors niveau; annulable), grille dans un `ScrollContainer`.
  - Vérificateur : `unreachable_urns` (parcours en largeur, vortex compris; l'eau est supposée comblable) signale une urne enfermée par des murs, sur n'importe quelle taille.
  - Tests : `test_big_levels_load_and_grid_follows_level_size` (64x48, bornes, tailles refusées, solveur sur niveau large), `test_level_camera_follows_and_stays_inside_the_level`, `test_editor_resizes_level_and_keeps_it_valid`; `Tests/big_level_integration_runner.gd` charge un 64x48 dans le vrai jeu (grille, caméra aux coins et au centre, marges, retour à un niveau normal). Validation : 89/89 tests, runners d'intégration (mondes 1-3, trois boss, grand niveau) OK.
  - Limites connues : rien n'a été vu à l'écran (tests sans fenêtre); le solveur ne peut pas prouver un grand niveau ouvert (la recherche explose avec la surface); les générateurs d'ennemis tournent aussi hors écran, ce qui peut gêner dans un grand niveau.
- [x] **TASK-5.5 : Monde 4 (Labyrinthe du Minotaure) : 19 niveaux + Méduse (niveau 20)**
  - 19 labyrinthes qui défilent : de 31x15 cases (niveau 1, défilement horizontal seulement) à 61x41 (niveau 19). Le niveau 20 reste l'arène de Méduse, en 16x15. Le niveau 3 (29x21) est le premier à défiler aussi vers le bas.
  - Génération : `Tools/maze_builder.py` (labyrinthe parfait, graine fixe) + `Tools/world4_maps.py` (les 19 niveaux, `python Tools/world4_maps.py` les régénère). Un labyrinthe de w x h salles fait (2w+1) x (2h+1) cases.
  - Le chemin du héros vers la fin est coupé par des rivières d'une case (1 à 5 selon le niveau), posées sur un couloir droit d'au moins 4 cases pour qu'une statue y glisse jusqu'à l'eau. Des générateurs de noggle (la réserve de statues) sont dans des impasses du côté du héros, les urnes dans les impasses de chaque région derrière une rivière, les autres ennemis (oiseau, sauteur, raseur de murs, ombre, bête de feu) dans des impasses, les vortex relient deux impasses d'une même région (jamais un contournement de rivière).
  - **Validé par le solveur** : `powershell -File Tools/solve_world.ps1 -World 4 -First 1 -Last 19` donne 19 niveaux « solvable » (méthode par fermeture, 1 à 5 s par niveau; elle tient parce que ces niveaux n'ont pas de bloc poussable). Vérificateur : aucune alerte, aucune urne enfermée.
  - Tests : `test_world_4_mazes_are_valid_and_scroll` (chargement, taille qui force le défilement, alertes, niveau 20 = Méduse, taille croissante); l'intégration charge les mondes 1 à 4 dans le vrai jeu. Validation : 90/90 tests, runners d'intégration OK.
  - Limites : rien n'a été vu à l'écran, donc le confort de jeu (caméra, lisibilité d'un grand labyrinthe, durée) n'est pas jugé; le chrono est une estimation (`150 + 3 x longueur du chemin + 25 x urnes`), pas mesurée; les vortex ne servent à rien pour le solveur (« warps are not needed ») : ce sont des raccourcis, pas des énigmes; la difficulté vient de la taille et des ennemis, pas d'un mécanisme nouveau; les ennemis (hors noggle) ne sont pas simulés par le solveur (il suppose qu'ils coopèrent).
- [⏸️] **TASK-5.6 : Mode "Special Game" (30 niveaux expert)** *(reporté)*

### 🚀 Reprise du développement cœur :
- [x] **TASK-5.7 : Système de sauvegarde persistante (Save System)**
  - `Scripts/save_manager.gd` : lecture/écriture `user://savegame.json`.
  - Données : monde/niveau débloqués par monde, meilleur score par niveau, score total, volumes BGM/SFX.
  - Reset silencieux si fichier absent ou corrompu (version mismatch).
  - Intégré dans `GameManager` : sauvegarde automatique à chaque victoire de niveau.
- [x] **TASK-5.8 : Éditeur de niveaux (`Tools/level_editor.tscn`)**
  - Peinture au glissement (clic gauche), effacement (clic droit), annuler/rétablir (Ctrl+Z / Ctrl+Y, 100 niveaux d'historique), Ctrl+S pour enregistrer.
  - Bouton « Vérifier » : validation structurelle (`LevelJsonLoader`) puis alertes sémantiques (`Scripts/level_checker.gd`) : départ/urne/ennemi sur case infranchissable, zapper/pusher hors de l'eau, éléments superposés, niveau sans urne, boss ou joueur hors arène.
  - Bouton « Tester le niveau » : joue le niveau édité dans le vrai jeu via `GameSession.custom_level_path`; retour automatique à l'éditeur (victoire, pause > carte du monde) avec le document restauré.
  - Un niveau de test ne modifie jamais la sauvegarde de campagne.
  - Tests : alertes du vérificateur, annuler/rétablir/effacer/plafond d'historique, routage de session de test.
  - Validation : 50/50 tests; lancement du jeu et de l'éditeur sans erreur de script.
  - Outils « Remplissage (terrain) » (4 voisins, s'arrête aux autres terrains, entités intactes) et « Rectangle (terrain, 2 clics) » (1er clic = coin marqué d'un cadre blanc, 2e clic remplit; changer d'outil annule). Un seul pas d'annulation par action. Test : `test_editor_fill_and_rectangle_tools`; 84/84 tests.
- [x] **TASK-5.9 : Éléments de niveau du jeu de référence**
  - Murs orange : `#` reste un mur simple, désormais orange. Pilier cassable : `b`, gris, détruit par un tir.
  - Trou d'eau (`o`) : personne ne marche dessus. Un bloc qui glisse passe par-dessus et ne s'y arrête jamais (il recule d'une case si besoin).
  - Case violette (`v`) : le héros marche dessus, pas les ennemis (`GridManager.is_enemy_walkable`). Les oiseaux la refusent aussi.
  - Bloc poussable bleu foncé (`push_blocks`, `Scenes/push_block.gd`) : glisse comme une statue, s'arrête contre un obstacle, coule dans l'eau et laisse un pont.
  - Bonus (`bonus_items`, `Scenes/bonus_item.gd`) : glace d'ambroisie (+500 points) et boule P violette (pétrifie tous les ennemis vivants, +300 points; le Flame Beast résiste).
  - Format JSON, éditeur (outils, légende K/G/O, vérificateur) et rendu mis à jour.
  - Tests : trous et cases violettes, glisse et noyade du bloc, bonus et boule P, aller-retour JSON.
  - Validation : 54/54 tests; démarrage du jeu et de l'éditeur sans erreur de script.
  - Reste à faire : les 15 niveaux du Monde 1 n'utilisent pas encore ces éléments. Les placer niveau par niveau avec l'éditeur.





---

## 🧭 PHASE 6 : Overworld & Navigation (Carte du Monde)

- [x] **TASK-6.1 : Écran de la Carte du Monde (Overworld Map)**
  - `Scenes/overworld_map.gd` : carte insulaire dessinée via `_draw()`.
  - Chemin de 16 cases (15 niveaux + 1 boss Cyclope) sur fond d'archipel.
  - Navigation clavier (flèches), sélection avec Entrée.
  - Cases colorées : vert=complété, beige=ouvert, violet=verrouillé, rouge=boss.

- [x] **TASK-6.2 : Déblocage progressif & transition animée**
  - `Scenes/scene_transition.gd` : fondu noir entre overworld et niveau de puzzle.
  - `unlock_next_level()` sur l'overworld : déplace le curseur et redessine.
  - `GameManager._on_victory_continue()` notifie l'overworld après chaque victoire.
  - Progression persistée dans `SaveManager`.

---

## 📋 PHASE 7 : Menus, UI/UX & Contrôles

- [x] **TASK-7.1 : Écran Titre complet**
  - `Scenes/title_screen.gd` + `title_screen.tscn` : fond nuit animé, étoiles, colonnes corinthiennes, vagues.
  - Titre animé, boutons Nouvelle Partie / Continuer / Options / Quitter, navigation clavier.
  - Déclaré comme scène de démarrage dans `project.godot`.

- [x] **TASK-7.2 : Menu Pause en jeu (In-Game Pause)**
  - `Scenes/pause_menu.gd` + `pause_menu.tscn` : overlay Control semi-transparent, touche Échap et navigation clavier.
  - Options Reprendre / Recommencer / Options / Carte du monde; pause réelle via `SceneTree.paused`.
  - Intégré dans `main_scene.gd` avec callbacks de restart et retour overworld.

- [x] **Correctif stabilité sauvegarde/tests (lié à TASK-5.7)**
  - `SaveManager` parse JSON avec `JSON.parse`, tolère données corrompues et valide/clamp les valeurs persistées.
  - Chemin de sauvegarde injectable; tests isolés sur fichiers `user://test_save_*.json`, sans écraser sauvegarde réelle.
  - Menu pause et test s'exécutent dans l'arbre Godot; test libère ses nœuds UI.

- [x] **TASK-7.3 : Menu Options & Paramètres**
  - `Scenes/options_menu.gd` + `.tscn` : panneau audio, affichage et référence commandes, accessible depuis titre et pause.
  - Sliders Musique/SFX persistants via SaveManager; bus `Music` et `SFX` séparés, application des valeurs sauvegardées au chargement.
  - Boutons plein écran/fenêtré et VSync appliqués via `DisplayServer`.
  - Aide commandes clavier/manette affichée dans l'interface.
  - Test de non-régression : persistance/lecture sliders, bus distincts, mute à zéro, contrôles affichage et création de l'UI.

- [x] **TASK-7.4 : Support des manettes (Gamepad / XInput)**
  - `Scripts/controller_input.gd` ajoute axes stick gauche et D-pad aux actions clavier existantes (configuration idempotente).
  - A / X : tir pétrifiant; B / Y : création de pilier; A accepte et B/Start ouvre/annule menus.
  - `Scripts/controller_feedback.gd` : vibration légère à tir et plus forte à poussée; no-op sûr sans périphérique.
  - Configuré à l’entrée du jeu, titre et overworld; options affichent rappel des contrôles.
  - Test de non-régression vérifie bindings, axes, idempotence et API vibration sans manette connectée.

- [x] **TASK-7.5 : Écran de score récapitulatif détaillé (Level Clear Screen)**
  - Écran victoire affiche score de niveau, points gagnés, urnes, ennemis écrasés, bonus de fin et bonus temps.
  - Décompte animé du score cumulé; affiche record personnel ou nouveau record.
  - Score du niveau distinct du score global : score de départ mémorisé à chaque chargement; record par niveau mis à jour avec points gagnés durant ce niveau.
  - Protection contre double déclenchement de fin; temps négatif donne bonus nul.
  - Tests couvrent formule des scores, arrondi/borne du chrono, breakdown UI et annonce du record.

---

## 🎨 PHASE 8 : Direction Artistique "Wonder Boy Switch" (Visuels HD)

- [x] **TASK-8.1 : Habillage des marges d'écran (Border Overlays)**
  - `Scenes/level_border_art.gd` dessine deux marges de 384x1080 avec panneaux marins, colonnes cannelées, chapiteaux, méandres grecs et médaillons de laurier/œil.
  - Motifs géométriques originaux générés en code; aucun sprite tiers ou asset protégé.
  - Instancié par `main_scene.gd`, sous HUD et sans chevauchement avec plateau x=384..1535.
  - Test vérifie exactement les rectangles de marge, le script décor et chargement du contrôleur de scène.
  - Validation Godot headless : 38/38 tests réussis, lancement sans erreur de script.

- [x] **TASK-8.2 : Héros grec original & animations procédurales**
  - `Scenes/hero_visual.gd` : personnage original dessiné par primitives Godot, sans sprites externes.
  - Tunique turquoise, sandales, peau/cheveux, couronne de laurier et artefact-tête de Gorgone tenu à la main.
  - Orientation haut/bas/gauche/droite, pas animé avec bob/stride, pose de poussée, lueur de tir, célébration, silhouette de marbre fissurée à la mort.
  - Intégré à `player.gd`; remplace placeholder bleu; sprite teinté restauré au blanc pour respecter palette.
  - Tests couvrent quatre directions, pose mouvement/poussée, tir, victoire, mort et palette du héros.
  - Validation : 39/39 tests; lancement headless sans erreur de script.

- [x] **TASK-8.3 : Bestiaire illustré & transformation commune**
  - `Scenes/enemy_visual.gd` dessine des silhouettes originales différenciées : Noggle, Birdie, Zapper/Pusher, scarabée, Minotaure, Ombre d'Hadès et élémentaire de feu.
  - Animation procédurale pour battement d'ailes, nage, marche, flammes et flottement; IA/type existants conservés.
  - `Scenes/petrification_visual.gd` fournit une transformation unique en statue grecque de marbre fissuré, quel que soit le type pétrifiable.
  - `Enemy.petrify()` masque la couche vivante après transition; yeux désactivés; les visuels `ColorRect` restent présents comme compatibilité avec sous-classes/effets hérités.
  - Flame Beast reste immunisé : ne déclenche pas le rendu statue.
  - Tests couvrent palettes/types, animation vivante, transformation partagée de plusieurs sous-classes et immunité.
  - Remarque : rendus sont des primitives vectorielles animées, pas des spritesheets frame-by-frame dessinés à la main.

- [x] **TASK-8.4 : Tileset procédural (Herbe, Eau, Glace, Marbre)**
  - `Scenes/tile_art_layer.gd` ajoute vagues/reflets animés à l'eau, veines aux dalles, givrage au sol glissant, joints et fissures au marbre/blocs.
  - Couche visuelle reste limitée au plateau de 16x15; logique de grille, collisions et types de tuiles inchangés.
  - Ponts et bordures boss gardent leur ordre d'affichage; décor nettoyé avec les visuels de niveau.
  - Test couvre chaque type de tuile, bounds exacts du plateau et activation/arrêt animation de l'eau.
  - Validation : 42/42 tests; lancement headless sans erreur de script.
  - Note : motifs dessinés en code comme art provisoire original; assets HD dessinés à la main restent une tâche d'art/polish future.

- [x] **TASK-8.5 : Effets visuels procéduraux**
  - `Scenes/game_vfx.gd` fournit effets temporaires dessinés en code : rayon divin vert/or, impacts, aura de pétrification, éclats de marbre, splash et ondes de pont.
  - Relié au tir du héros, collisions projectile/ennemis/boss/murs, pétrification, bris/écrasement et insertion d'une statue dans l'eau.
  - Effets auto-libérés; durées et spawn parent défensivement validés; gameplay/collisions inchangés.
  - Test couvre types/durées, direction, spawn et parent invalide.
  - Validation : 43/43 tests; lancement headless sans erreur de script.
  - Note : VFX produits par primitives 2D, pas shaders GPU ni sprites de particules HD dessinés.

---

## 🎵 PHASE 9 : Audio & Musiques Complètes

- [x] **TASK-9.1 : Musiques d'ambiance procédurales par monde (BGM)**
  - `SoundManager` génère 4 boucles originales en PCM : motifs mélodiques, basses pulsées et timbres différents par biome.
  - Profils distincts îles grecques / Enfers / Olympe / Labyrinthe (tempo, gamme, racine et waveform).
  - `GameManager` sélectionne thème par monde au chargement; changement de niveau dans même monde ne redémarre pas piste.
  - Lecture sur bus Music existant, compatible slider et sauvegarde de volume TASK-7.3.
  - Test vérifie données WAV non vides, fréquence, boucle et distinction des quatre thèmes.
  - Validation : 44/44 tests; démarrage headless sans erreur de script.
  - Note : musique générée par synthèse simple, pas enregistrement d'instruments acoustiques.

- [x] **TASK-9.2 : Musiques d'événements & Boss**
  - `SoundManager.generate_sfx()` synthétise en 16 bits (tons + bruit filtré mixés dans un tampon flottant), déterministe et mis en cache.
  - Thème de boss en boucle (148 BPM, riff phrygien, basse, grosse caisse, caisse claire) : `play_boss_music()` au spawn du boss, `end_boss_music()` rend le thème du monde à sa défaite.
  - Fanfare de fin de niveau; fanfare longue pour la victoire finale (monde 4, niveau 20); jingle de Game Over en ligne mineure descendante.
  - Remarque : la musique reste coupée par `MUSIC_ENABLED := false` (décision antérieure, trop forte); le thème de boss en dépend aussi. Les fanfares et jingles sont des SFX et restent audibles.

- [x] **TASK-9.3 : Bruitages haute fidélité (SFX)**
  - Écrasement de bloc : coup sourd grave, craquement de pierre et grondement.
  - Bris de statue : tintements de marbre sur gravats; plouf : corps d'eau, embruns et bulles; regard pétrifiant : souffle montant avec bourdonnement scintillant.
  - Test : sons non vides, 16 bits, distincts, déterministes; seul le thème de boss boucle; fanfare finale plus longue; nom inconnu retourne null.
  - Validation : 73/73 tests; démarrage du jeu et de l'éditeur sans erreur de script.
  - Note : sons de synthèse, pas des enregistrements.

- [x] **TASK-9.4 : Musique douce de la Grèce antique (remplace les boucles 8 bits)**
  - Les anciennes boucles (carré/triangle 8 bits, crête à 0 dB) étaient jugées trop fortes et agressives : la musique était coupée. `Scripts/ancient_music.gd` (`AncientMusic`) synthétise de nouveaux thèmes : une **lyre** (corde pincée, partiels qui s'éteignent à des vitesses différentes) joue un arpège lent, une **flûte de type aulos** (sinus soufflé, attaque lente, léger vibrato) chante la mélodie, un **bourdon** très discret (tonique et quinte) tient l'ensemble, un écho léger donne la salle.
  - **Un mode grec par monde** : 1 îles (dorien, 72 BPM), 2 Hadès (phrygien, grave, 56 BPM), 3 Olympe (lydien, clair, 76 BPM), 4 labyrinthe (mixolydien, 64 BPM). Boss : phrygien avec un tambourin sur cadre très doux (84 BPM), au lieu du riff de scie et de la caisse claire. Les mélodies n'utilisent que des notes de leur mode.
  - Les fanfares de niveau, de victoire finale et le jingle de Game Over sont refaits avec les mêmes instruments (ils étaient en ondes carrées).
  - **Niveau sonore mesuré** (`Tools/export_music.gd`) : crête -10,5 dB et niveau moyen vers -21 dB (avant : crête 0 dB, moyen -1 dB), plus aucun saut brusque entre échantillons, boucles sans clic (écart de raccord < 0,01), thèmes de 23 à 34 s (avant 4 à 6 s, qui répétaient trop vite).
  - `MUSIC_ENABLED := true` : la musique est réactivée; le curseur Musique des Options règle toujours le volume. Anciens générateurs et constantes supprimés.
  - `Tools/export_music.gd` écrit des WAV dans `Tools/music_preview/` (ignoré par git) pour les écouter, et affiche les mesures.
  - Tests : `test_music_is_soft_greek_and_loops_without_a_click` (niveau, sauts, raccord, durée, notes du mode, mesures de 4 temps, fanfares qui finissent en silence), `Tests/music_integration_runner.gd` (la musique démarre dans le jeu, ne redémarre pas entre deux niveaux d'un monde, change de monde, laisse la place au thème de boss et le rend). Validation : 92/92 tests.
  - **Limites : je n'ai rien écouté.** Les mesures disent « doux et sans clic », pas « beau ». La synthèse reste simple (pas de vrais instruments); le rendu de chaque thème prend 1 à 2 s au premier lancement du monde (mis en cache ensuite), ce qui peut faire une courte pause au chargement.

---

## 🪞 PHASE 10 : Puzzles à Lumière & Mécanismes (ajout hors plan initial)

- [x] **TASK-10.1 : Miroirs, interrupteurs et portes**
  - **Miroirs** (`Scenes/mirror_tile.gd`, `mirrors` en JSON, `orientation` `slash` ou `backslash`) : solides comme un mur, plient le rayon de 90° au centre de la case (`MAX_BOUNCES` coupe les boucles). Le héros tourne le miroir en face de lui avec E / épaule gauche (`rotate_mirror`). Un rayon renvoyé peut tuer le héros.
  - **Interrupteurs** (`switch_tile.gd`, `switches`) : plaque tenue par un bloc poussable ou une statue pétrifiée (20 s, renouvelée par un nouveau tir).
  - **Portes** (`door_tile.gd`, `doors`) : barrière sur l'arête entre deux cases, liée aux interrupteurs de même `id`; ouverte seulement quand TOUS les interrupteurs de cet id sont tenus. Bloque héros, ennemis, statues, blocs et rayon.
  - Format JSON, chargeur (validation), éditeur (outils Miroir/Interrupteur/Porte, rendu des arêtes) et vérificateur (porte sans interrupteur, interrupteur sans porte, porte entre deux murs) mis à jour.
  - Commande `break_statue` (Q / épaule droite) ajoutée.
  - Aide des commandes (Options) : ajout de « Tourner le miroir en face ».
  - Correctif : le test d'éditeur ne lève plus d'erreur `popup_centered` hors arbre.
  - Validation : 73/73 tests; démarrage du jeu et de l'éditeur sans erreur de script.
  - Reste à faire : aucun des 15 niveaux du Monde 1 n'utilise ces éléments; les placer avec l'éditeur.

- [x] **TASK-10.2 : Marteau (Hammer)**
  - Un marteau = un **pivot** et une **tête** sur l'une des 4 cases voisines (`hammers` en JSON : `pos` du pivot, `direction` de la tête). Pivot et tête sont solides comme un mur; la tête balaie le carré 3x3 autour du pivot. Pivot interdit sur le bord de la grille.
  - **Choc latéral** : un bloc ou une statue qui arrive contre un CÔTÉ de la tête s'arrête, la tête fait 3/4 de tour et l'envoie dans la direction où elle pointait. Bloc venu de la gauche : 3/4 de tour horaire; venu de la droite : 3/4 antihoraire. La tête finit du côté d'où venait le bloc et y reste (le marteau garde son état).
  - **Héros** : debout sur le côté de la tête, il la pousse d'un quart de tour (une poussée par appui de touche).
  - **Autre contact** (bout de la tête, pivot, tête en plein balayage) : le bloc s'arrête comme contre un mur.
  - Le marteau **refuse de tourner** (bloc arrêté comme contre un mur) si un mur, un générateur, un miroir, un bloc, un autre marteau, le héros ou une statue gêne le balayage, ou si le bloc n'a nulle part où partir.
  - Règles dans `GridManager` (`hammer_deflection`, `hammer_hit`, `can_hammer_turn`, `turn_hammer`) : la tête tourne instantanément; les cases balayées restent solides jusqu'à la fin de l'animation (`Scenes/hammer_tile.gd`, `Scripts/slide_motion.gd` fait attendre le bloc frappé). Un filet de sécurité termine le balayage si le bloc disparaît en route.
  - Ennemis, oiseaux, nageurs, regard pétrifiant et création de pilier traitent le marteau comme un mur. Plusieurs coups successifs sur une trajectoire sont limités à 8.
  - Éditeur : outil « Marteau » (clic = placer, re-clic = tourner la tête d'un quart de tour horaire), marqueur `H`. Vérificateur : mur dans le 3x3, pivot sur case infranchissable, marteaux qui se chevauchent. Son d'impact `play_hammer`.
  - Tests : règles de déviation pour les 16 combinaisons, bloc venu des deux côtés, bout et pivot, refus (mur, pas de place, balayage gêné, héros), poussée du héros, solidité pendant le balayage, format JSON, éditeur et vérificateur. Validation : 80/80 tests; démarrage du jeu et de l'éditeur sans erreur.
  - Reste à faire : écouter le son et ajuster la durée du balayage (0,45 s); aucun niveau n'utilise encore le marteau.

---

## 🐞 Correctifs signalés en jeu

- [x] **Double pont** : une statue poussée dans l'eau restait dans le groupe `enemies` et dans `GameManager.enemies` pendant les 0,35 s de son animation de chute. Avec une touche maintenue, le héros la repoussait une seconde fois, ce qui faisait un deuxième pont une case plus loin. `Enemy._leave_the_game_as_bridge()` la retire des deux listes dès que le pont existe; `Player.try_push_statue` refuse une statue qui glisse encore ou qui a disparu.
- [x] **Ennemis dans l'eau** : on pouvait pétrifier un zapper (ou un oiseau au-dessus de l'eau), puis le pousser et marcher sur l'eau sans pont. `Enemy.is_petrifiable()` est faux sur une case d'eau; le regard n'a aucun effet et l'ennemi clignote. Hors de l'eau, un zapper se pétrifie toujours (sbires de l'Hydre, qui apparaissent sur le sol de l'arène).
- [x] **Retry après Game Over** : le bouton rechargeait le niveau mais laissait l'écran affiché, le héros restait « mort » pour le jeu (`is_player_dead`, donc chrono arrêté et aucun ennemi ne pouvait le toucher) et dessiné en pierre. `_on_game_over_retry` ferme l'écran, remet les vies et le HUD, appelle `Player.respawn()`; `main_scene` remet aussi le dessin du héros et ses états. `show_game_over_screen` n'ouvre plus qu'un écran à la fois.
- [x] **Boss vaincu sans suite** : battre un boss ouvrait seulement la sortie de l'arène. Les niveaux de boss n'ont pas d'urnes et la victoire n'était déclenchée que par la dernière urne, donc le niveau ne se terminait jamais : ni écran de victoire, ni score, ni sauvegarde, ni déblocage du monde suivant, et le chrono continuait. `GameManager._on_boss_defeated` appelle maintenant `level_complete()`. Autre défaut trouvé en route : « Continuer » rouvrait la carte du monde qu'on venait de finir, alors que la carte n'affiche qu'un monde à la fois et que le monde suivant n'a pas d'autre accès. `next_scene_after_victory()` ouvre le niveau 1 du monde suivant, et après le dernier boss (Méduse) le jeu revient à l'écran titre. Test : `Tests/boss_victory_integration_runner.gd` (les 4 boss, par appel direct puis avec de vraies statues pétrifiées qui glissent contre le boss, puis après un Game Over et un Retry; écran de victoire, score, sauvegarde, déblocage, destination de « Continuer »). Il échouait avant le correctif (6 problèmes par boss).
- Limite : il n'y a toujours pas d'écran de fin de campagne après Méduse (retour à l'écran titre); jamais vu à l'écran.
- Tests : `test_enemies_on_water_resist_the_gaze_and_sinking_statues_are_not_pushable` et `Tests/bug_regression_integration_runner.gd` (les trois scénarios dans la vraie scène, sans fenêtre). Les scénarios échouaient avant les correctifs (11 problèmes relevés), ils passent après. Validation : 91/91 tests, tous les runners d'intégration OK.
- Limites : jamais vu à l'écran; la cause exacte du double pont est celle que le test reproduit (touche maintenue), pas forcément la seule; le Game Over ne propose toujours que « Retry » (pas de retour à la carte).

---

## 🛡️ Durcissement & refactorisation

- [x] **Données non fiables** : `LevelJsonLoader.validate_value_types()` rejette les types erronés (intervalle, motif, durée, identifiants, boss) et borne durée (3600 s), intervalle de génération (0,5 s min), vie du boss (99), nom (100 car.) et taille de fichier (256 Ko). `SaveManager` ramène les valeurs non numériques aux défauts et plafonne les scores. Test : `test_untrusted_level_and_save_data_never_crash`.
- [x] **Licence** : le pack Craftpix (`Assets/Pix/`) n'est plus versionné (sources non redistribuables); il reste en local, hors du jeu.
- [x] **Refactorisation** (sans changement de comportement) :
  - `Scripts/scene_lookup.gd` (`SceneLookup.main_scene`, `effect_parent`) remplace 25 recherches répétées du nœud `Main`; renvoie `null` hors de l'arbre au lieu de planter.
  - `_play_sound()` remplace 17 blocs `if sound_manager and has_method(...)` (`GameManager`, `Player`, `Enemy`).
  - `GameManager.clear_level()` : une boucle sur 15 listes remplace 15 boucles copiées (-65 lignes).
  - `Player.SLIDABLE_TILES` / `PLAIN_FLOOR_TILES` remplacent deux conditions de 9 et 4 `or`.
  - Éditeur : liste d'ennemis partagée avec le vérificateur, et lecture de fichier non dupliquée.
  - Validation : 74/74 tests, 4 runners d'intégration, démarrage du jeu et de l'éditeur sans erreur.


---

### Monde 1, niveaux 1 à 8 : refonte d'après les cartes de l'original (Garden Land)
- [x] **Niveaux 1 à 6 plus longs, détroits d'une case** : l'original (cartes de vgmaps, Garden Land A à Q) fait des détroits d'une seule case; la durée vient du nombre d'îlots à joindre, et les glaces sont des bonus de points (`G`, ambroisie) sur des îlots. Ponts mesurés par le solveur : 2, 3, 3, 3, 4, 4 (avant : 1, 2, 2, 2, 3, 2). Temps limites 130 à 200 s.
  - `Scripts/level_solver.gd` : le mode fermeture donne `needed`, le nombre de ponts que le niveau demande vraiment (borne haute : la traversée la plus courte à pied, ou l'élagage des ponts).
  - `Tools/solve_levels.gd` : plancher `WORLD_1_MIN_BRIDGES` pour les niveaux 1 à 6 (affiche `too short`). `Tests/test_runner.gd` (`test_solver_finishes_every_world_1_level`) le vérifie aussi.
  - `Tools/world1_maps.py` génère les niveaux 1 à 8 (il avait un marqueur `@@L456@@` qui le rendait invalide).
  - Niveaux 7 et 8 : premiers niveaux avec le pilier (Ctrl), prouvés par le solveur en 6 actions.
  - `Tests/level_play_runner.gd -- 1 1` joue le niveau 1 avec le code du jeu (statues créées sur place, sans tir), sans fenêtre.
- Limites : le niveau 9 reste à faire (le solveur exige 7 actions et je n'ai pas dépassé 6); les niveaux 10 à 19 datent encore de novembre et le 19 échoue au solveur (1 action au lieu de 14); les niveaux 2 à 6 sont prouvés faisables mais pas joués; le nombre de ponts est une estimation par le haut; rien n'a été joué à l'écran, ni mesuré en temps de jeu. Cartes de l'original : seuls A et B vus en détail, les autres sur la vue d'ensemble.