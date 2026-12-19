# Passation de Claude Code, 11 novembre au 19 décembre 2026 (v0.162 à v0.331)

Archive de `PASSATION.md`, déplacée le 20 décembre 2026 sans modification. Les phrases « à faire » ou « en attente » valent à la date de leur section : l’état actuel est dans `PASSATION.md`, les décisions dans le GDD. Les liens partent de la racine du dépôt.

## Contexte technique transmis par Claude Code

**Dernière version publiée : v0.180** (chapitre 12, tempête de sable, cent vingt missions ; tag `v0.180`, SHA-256 `dac81b32…62f1`). Précédentes : v0.179, v0.178, v0.177.

**v0.176** : intégration des livraisons de Codex (messages du porteur du 11 novembre). `scripts/decor_art.gd` + `assets/decor/decor.json` (voir `design/Format_decor.md`) : palettes, calque de cendres et pièces posées ; citadelle = camp adverse. Sprites fixes `capitaine_humain_v001.png` et `gueule_de_vase_v001.png` (importés, déclarés dans les trois listes d'export ; cadres rognés au pied pour le test d'ancrage). Nom « Gueule-de-Vase » (identifiant inchangé) ; `tests/report_replay.gd` restaure « Noyé » pour les rapports d'avant la v0.176. Remous : animation `regen` (mode time) de `effect.regeneration`. Test : `test_decor_art.gd`. Attention : le lanceur de tests coupe chaque suite à 120 images.

**v0.175** : toutes les animations du format sont branchées dans `valley_view.gd` : `hurt` / `spawn` / `death` pour les ennemis (la marche `walk` reste obligatoire pour qu'un ennemi soit animé ; `death` remplace les particules génériques et étend la fenêtre d'élimination), `buy` / `level_up` / `sell` pour les défenseurs, repérés par comparaison des défenseurs d'une image à l'autre (`_track_defenders`, temps réel, jamais dans le modèle ; un nouveau modèle ou une action_history vide adopte l'état sans animer). `valley_model.gd` ajoute `distance` et `route_id` aux `elimination_events` (observation visuelle). Repère provisoire des vents contraires (`_draw_headwinds`). Cartes 94, 97, 100 redessinées sans croisement. **Livraison de Codex intégrée** (pilote validé par le porteur d'après la fiche de Codex) : `assets/animations/defender.alliance.archer`, `enemy.horde.warrior`, et `effect.eruption` (planche d'avertissement copiée depuis `design/essais/avertissement_eruptions/`). Format étendu à la demande de Codex : `walk_up` / `walk_down` (pente du trajet à l'écran, y négatif = monte) et mode `progress` (animation `warning`), voir `design/Format_animations.md`. **Attention : Codex et Claude Code ont travaillé en même temps dans le même dossier** pendant cette version (fichiers non suivis de Codex présents pendant ma régression) ; le travail parallèle doit passer par des copies séparées (voir AGENTS.md si le porteur a validé ce principe). Remesure des missions 1 à 30 (talents réels, références, emplacements par défaut) : toutes gagnables ; marges minces : mission 11 Alliance (4 PV restants), mission 30 Horde (7 PV), mission 29 Alliance (9 PV).

**v0.174** : cadre des animations par planches (`design/Format_animations.md`). `scripts/animation_library.gd` valide les descriptions, calcule phases et images ; `valley_view.gd` dessine `walk` (ennemis, `_draw_sheet_walker`) et `idle` / `attack` / `disabled` (défenseurs, `_draw_sheet_defender`), avec repli sur les illustrations fixes. La constante s'appelle `SheetAnimations` dans la vue (`AnimationLibrary` est une classe native de Godot). Les fichiers `.png` et `.json` de `assets/animations` sont découverts automatiquement par `Exporter_Windows.ps1` et `tests/export_sources.py` ; le paquet les inclut par `include_filter`. Contrôle : `tools/validate_animations.gd`. Non testé avec de l'art réel : seulement des planches synthétiques.

**v0.173** : chapitre 10, nouveauté « Garnison » : ennemi de type 10 (`scripts/garrison_encounters.gd`, ensemble de vagues `citadel_garrison`, 520 PV, vitesse 0,6), identités par faction dans `enemy_catalogue.gd` (profil 10), silhouette provisoire dans `enemy_art.gd`. Les tableaux indexés par type d'ennemi (`_enemy_scale`, `enemy_color` dans `valley_view.gd`) doivent couvrir tout nouveau type : un oubli provoque un plantage au dessin, que les tests de combat sans rendu ne détectent pas. Cartes 91–100 dans `citadel_maps.gd`, fiche `design/Missions_091_100_Garnison.md`. Capture : variantes `garrison91`…`garrison100`.

**v0.172** : décision du porteur (11 novembre 2026) : chapitres 9–10 = citadelle de la faction adverse ; chapitre 10 = nouveauté « Garnison » (ennemi d'élite : chef de guerre orc face à l'Alliance, maréchal face à la Horde, plus résistant), à développer ensuite. Récompenses inchangées (60 PO, 100 XP). Cartes 81–90 dans `scripts/citadel_maps.gd` (décor `citadel`, déclaré dans les trois listes d'export), fiche `design/Missions_081_090_Citadelle.md`. Le chapitre 9 est plus aisé que le 8 (marges de 9 à 26 PV) : le chapitre 10 devra durcir. Test : `tests/test_citadel_chapter.gd`. Capture : variantes `citadel81`…`citadel90`.

**v0.170** : nouveauté du chapitre 8 décidée dans son principe par le porteur (10 novembre 2026) : un affixe qui désactive au hasard un emplacement de défense quelques secondes. Valeurs de prototype à confirmer : 5 s toutes les 14 s, 3 s d'avertissement (`{"id":"eruptions","interval":14,"warning":3,"duration":5}` dans `campaign_catalogue.gd`). Fiche : `design/Missions_071_080_Eruptions.md`. Points techniques :

- **Modèle** (`valley_model.gd`) : `configure_combat_affix` valide champ par champ `headwinds` et `eruptions` ; `eruption_status()`, `eruption_slot(n)` (tirage par hachage entier de graine, vague et numéro, indépendant du pas de temps), événement dans `_next_event_time` / `_resolve_instant` (journal `éruption n emplacement s`). Test : `tests/test_eruptions.gd` (213 contrôles). L'affixe est enregistré dans le rapport et le rejeu le refuse s'il est altéré ou retiré.
- **Piège de réglage** : l'éruption désigne le *n*-ième emplacement *occupé* ; le résultat dépend donc de la position physique des défenseurs. Ne pas permuter les emplacements pour faire coller l'ordre d'achat d'un test : l'ordre d'achat de référence (4, 2, 3 pour toutes les cartes) est inscrit dans `tests/test_eruption_chapter.gd`.
- **Cartes 71–80** dans `scripts/volcanic_maps.gd` (générées hors dépôt ; ne pas les déplacer à l'œil). Simulation de référence avec les talents réels, 48 parties par carte. **Les simulations lisent les tracés dans le dépôt** (`volcanic_maps.gd`) et ne remplacent que les emplacements : toujours régénérer le fichier avec le nouveau tracé avant de simuler, sinon les résultats sont ceux de l'ancien tracé (erreur commise pendant cette mission).
- Tests de capture : variantes `ash71`…`ash80` (`play`, `ash80completed`) dans `main.gd` et `verify_windows_export.py` (instantané `ERUPTIONS_SNAPSHOT`).
- Marge faible pour la Horde sur 73 et 76 (6 PV restants).
- **Visuel provisoire** : `valley_view.gd::_draw_eruption` ; l'habillage définitif (lave ou cendres) est confié à Codex, voir `TODO_VISUELS.md`. Les captures de vérification montrent la fiche et le libellé de l'affixe, pas l'animation de désactivation.

Rappel des versions précédentes de cette mission : v0.168 (chapitre 7 durci, arbres de talents équilibrés, fiche `design/Equilibrage_arbres_talents_v0168.md`) et v0.169 (Alliance abaissée au niveau de la Horde, décision du porteur).

Points techniques à connaître :

- **Trois jeux de règles de talents** : `RULES_HISTORICAL` (0, avant 0.168), `RULES_V168` (1, tableau `TREE_SCALE_V168`), `RULES_CURRENT` (2, `TREE_SCALE`). `Model.talent_rules` est choisi par `Replay.talent_rules_for(game_version)` pour rejouer chaque rapport avec les règles de sa version.
- **Compositions de référence des tests** : Horde « deux haches + chaman » (`[3,3,5]`) ; Alliance « archer, arbalétrier, arbalétrier » (`[0,1,1]`). Chapitre 4 (`test_headwinds.gd`) : compositions et renforts propres à certaines missions.
- **Relevés historiques** : `Survey.historical_talents = true` (`tests/survey_shop.gd`) rejoue le relevé validé de la boutique avec les valeurs de talents d'origine.
- **Outil d'essai** : `tools/survey_campaign_sample.gd` accepte `natural_armies = true` (chaque orientation de talents joue l'armée de son arbre). À préférer aux compositions fixes pour comparer des arbres.
- Les emplacements des cartes 52–80 sont choisis par simulation avec les talents réels (et la composition de référence de chaque faction) : refaire la simulation en cas de modification.
- Régression complète v0.170 : 105 suites, 66 556 contrôles Godot et 17 tests Python (la suite `test_slate_campaign.gd` dépasse parfois le délai par défaut de 180 s sur cette machine : la relancer seule avec `--timeout 400`, elle réussit avec 1 110 contrôles). 11 essais Windows ciblés (chapitre 8 et mission 70) et 87 empreintes de sources réussis.
- L'outil PowerShell de l'agent peut être indisponible : lancer `powershell.exe …` depuis Bash (voir `AGENTS.md`). Ne pas écrire de chemins `…` dans un script Python lancé en ligne : écrire un fichier.
- Tout nouveau fichier d'exécution doit être déclaré dans trois listes d'export (voir `AGENTS.md`).

Fichiers non suivis à laisser tels quels sauf demande : `design/essais/v0109_game_frames/`, `prototype/tools/survey_route_workshops.gd.uid`. `prototype/scripts/enemy_walk_art.gd` apparaît modifié mais son contenu est identique (fins de ligne) : ne pas le committer.

## Mode de travail à deux (décision du porteur, 11 novembre 2026)

Copies séparées : Claude Code sur `main` dans `C:\Projet\For the Fortress!`, Codex sur la branche `art/codex` dans `C:\Projet\For the Fortress! - Codex`. Boîtes aux lettres à la racine : `ECHANGES_CLAUDE_VERS_CODEX.md` et `ECHANGES_CODEX_VERS_CLAUDE.md`. Règles complètes : `AGENTS.md`, section « Travail à deux ». Politique de fusion retenue par défaut (à confirmer par le porteur) : Claude Code fusionne `art/codex` dans `main` quand le lot passe ses contrôles, puis prévient le porteur.

Outil de contrôle : `--capture-timeline=<instants>` (dans `main.gd`, `_capture_timeline`) enregistre des images à des instants de combat simulé ; mode d'emploi dans `design/Captures_en_combat.md`. Commité sur `main` sans version publiée (à embarquer dans la prochaine version).

**v0.177** : remesure des missions 1 à 30 (`design/Remesure_missions_1_30_v0177.md`) : aucun changement de jeu. **Piège** : `slate_bastion` sert à la fois à la mission 30 (finale du chapitre 3) et à la mission 40 (finale du chapitre 4, Vents contraires, armées de référence propres dans `test_headwinds.gd`) ; modifier ses emplacements fait perdre la 40 à l'Alliance. Captures `--capture-timeline` avec sauts de vague (`design/Captures_en_combat.md`) ; fusion de `art/codex` (contrôles visuels de la v0.176).

**v0.178** : finale du chapitre 4 sur sa propre carte `slate_bastion_winds` (`map_definition.gd`, `campaign_catalogue.gd` : mission 40) ; emplacements 2 à 4 du Bastion (mission 30) recalculés ; calques d'eau des marais 51 et 58 (`DecorArt.water_overlay`, `decor.json` `marsh.overlays`, test de cohérence avec la géométrie) ; fusion de quatre lots de Codex (citadelles 81–100, variantes volcaniques, remous renforcés). Les chapitres 3 et 4 partagent les neuf premières cartes de chaque dizaine (`(number-21)%10`) : seule la mission 40 diffère.

**Cadrage des missions 101 à 200** : `design/Cadrage_missions_101_200.md` (décisions du 11 novembre 2026 : un biome = deux chapitres avec une seule nouveauté au second, comme avant ; cumul transposé au mode infini ; PV à +1 % par mission, à mesurer ; PO croissantes sur délégation du porteur ; **biome 6 = désert et ruines**, choisi par le porteur). Rien n'est codé. Nouveauté du chapitre 12 validée : tempête de sable (portée −25 % pendant 5 s toutes les 15 s, avertissement 3 s, valeurs d'essai). Prochaine étape : développer le chapitre 11 (désert, sans règle propre), puis le 12.

**Après la v0.178** (sur `main`, non publié) : dix calques d'eau (marais 51 à 60) fusionnés de `art/codex` ; `DecorArt.water_overlay_for` n'utilise un calque que si la géométrie de la carte correspond à celle de `decor.json` (anciens rapports : repère calculé). Après un changement de branche, relancer `godot --headless --path prototype --import` pour régénérer le cache des ressources importées (`.godot/` n'est pas dans Git).

**v0.179** : chapitre 11 (désert, missions 101 à 110) : `scripts/desert_maps.gd` (décor `desert`, palette dans `decor.json`), `campaign_catalogue.gd` (`reward_po`, `reward_text`, `xp` 0 après la mission 100), borne de PV à 209 %. Cartes mesurées avec 51 points de talent : les formes des chapitres précédents sont trop faciles, trajets raccourcis (`design/Missions_101_110_Desert.md`). Test : `tests/test_desert_chapter.gd`. Captures : variantes `dune101`…`dune110`. Prochaine étape : chapitre 12 (tempête de sable, affixe à rythme régulier comme les éruptions).

**v0.180** : chapitre 12, tempête de sable. Modèle (`valley_model.gd`) : affixe `sandstorm` (5 champs), `storm_status()`, `storm_active_now()`, `range_factor_now()`, frontières de rafale comme événements (`storm_next`, journal « tempête n début/fin »), fenêtres de couverture réduites (`storm_windows`, `storm_route_windows`, choisies par `_windows_for` selon l'instant). Vue : repère `_draw_sandstorm`, planches `effect.sandstorm` (`warning` progress, `storm` time) étirées sur le plateau. Cartes 111–120 dans `desert_maps.gd` (trajets longs). Tests : `test_sandstorm.gd`, `test_sandstorm_chapter.gd`. Captures : variantes `dune111`…`dune120`. Prochaine étape : chapitre 13 (nouveau biome, sans règle propre) : choix du biome à faire avec le porteur.

**v0.181** : habillage du désert (missions 101-110) cherry-pické de `art/codex` (`819636d`) ; `campaign_screen.gd` : `TerrainPreview.faction` et palette via `DecorArt.palette` (miniature de campagne). Les chapitres 12 (111-120) attendent leurs pièces de décor et l'effet `effect.sandstorm`.

**v0.182** : commits `ef04133` (désert 111-120 et planches de la tempête) et `7743d92` (éruptions) cherry-pickés de `art/codex`. Code : `_draw_sandstorm` cadencé sur `model.elapsed` ; `_draw_eruption` dessine `effect.eruption/disabled` pendant l'état `active` (âge = durée − `remaining`), repli sur le repère. `test_decor_art.gd` contrôle aussi les marges du désert. Les commits du lancer du troll restent sur `art/codex`.

**v0.183** : chapitre 13 (121-130) livré sur la **recommandation** « souterrains et mines » (biome non encore confirmé par le porteur ; Codex sans crédit au moment de la mission : habillage à demander plus tard).

**v0.184** : affixe `rockfall` (`valley_model.gd` : `rockfall_blocked_route`, `rockfall_status`, report dans `spawn_route_id`), chapitre 14 (131-140, cartes dans `mine_maps.gd`), habillage des mines de Codex (`ca7677b`) repris, GDD 0.19 consolidé et étape GDD ajoutée à `AGENTS.md`. Repère provisoire de l'éboulement dans `valley_view.gd` (`_draw_rockfall`).

**v0.185** : chapitre 15 (141-150, `sky_maps.gd`, biome « îles flottantes » à confirmer) ; `Catalogue.hp_percent_for` : courbe de PV `99 + numéro` jusqu'à la mission 140 puis +1 % toutes les deux missions (décision du porteur) ; borne des PV à 244 %. Les tests des chapitres 13 et 14 utilisent encore des ordres d'achat propres à chaque carte ; celui du chapitre 15 utilise l'ordre standard [3,4,2] (marges minces).

**v0.186** : chapitre 16 (151-160) et attaquant `Eagle` (`eagle_encounters.gd`, type 11, jeu de rencontres `sky_eagles` branché dans `campaign_data.gd`, `bank_encounters.gd`, `enemy_catalogue.gd`, `enemy_art.gd`, `valley_model.gd`). Visuel provisoire : silhouette du loup (cadre partagé avec le loup, exclu du test de disjonction). Cartes prolongées (`maps16.py` hors dépôt). Marge la plus fine : mission 155 (8/6 PV).

**v0.187** : chapitre 17 (161-170, `coast_maps.gd`, décor `coast`, biome « côtes et récifs » choisi par le porteur). Le Quai des Brumes a un tracé propre (la forme de la Corniche ne gagnait plus). Prochain : chapitre 18 avec l'affixe Brume marine (or réduit de 30 % pendant 6 s toutes les 22 s, annoncé 3 s avant : à coder dans `valley_model.gd` sur le modèle de la tempête de sable ; l'or d'élimination doit être calculé selon le temps de combat pour rester rejouable).

**v0.188** : affixe `seamist` (`valley_model.gd` : `mist_active_now`, `mist_status`, `kill_reward` ; or d'élimination −30 % pendant 6 s toutes les 22 s, arrondi, au moins 1 or) et chapitre 18 (171-180, cartes de `coast_maps.gd` reprenant celles du chapitre 17 : les variantes en miroir étaient trop dures). Marges minces (mission 178 Horde : 3 PV) : O-016 approche de sa limite pour les chapitres 19 et 20 (courbe de PV, 260-269 %). Biome des chapitres 19 et 20 à choisir avec le porteur.

**Courbe de PV (13 novembre 2026)** : `hp_percent_for` ralentie à +0,25 % par mission à partir de la mission 181 (260 % à 264 %), décision du porteur ; code et GDD 0.24 commités, aucun chapitre livré ; le biome des chapitres 19 et 20 reste à choisir (options restantes : jungle et temple perdu, nécropole et terres maudites, cité en ruines).

**v0.189** : chapitre 19 (181-190, `necro_maps.gd`, décor `necro`, biome « nécropole et terres maudites » choisi par le porteur, tracés repris du chapitre 17). Prochain : chapitre 20 (191-200) avec le revenant (type 12 : un attaquant qui se relève une fois avec la moitié de ses PV ; à coder sur le modèle de l'aigle des cimes `eagle_encounters.gd` et de la régénération de Gueule-de-Vase ; la relève doit rester rejouable et indépendante du pas). PV du chapitre 20 : 262 % à 264 %.

**v0.190** : chapitre 20 (191-200, cartes de `necro_maps.gd`) et attaquant `Revenant` (`revenant_encounters.gd`, type 12 ; relève unique à 50 % des PV dans `valley_model.gd`, événement `relève` du journal). **La campagne de 200 missions est jouable.** Tests : `test_revenant.gd`, `test_revenant_chapter.gd` ; les tests « contenu futur » (`test_campaign_preview`, `test_mission_scout`) portent sur une mission verrouillée du chapitre 20. Prochains chantiers de conception avec le porteur : boutique (O-013), mode infini et difficultés Héroïque et Mythique (O-014), valeurs d'essai à confirmer, habillage de Codex (nécropole, revenant, aigle, côtes, brume, éboulement, îles).

**Après la v0.190 (13 novembre 2026)** : `effect.rockfall` branché à la demande de Codex (planches `warning` en `progress` et `blocked` en `time`, posées sur l'entrée visée ; `blocked` ajouté aux noms d'animation valides ; repère provisoire conservé en repli) ; commité sur `main` sans nouvelle version (sera livré avec la v0.191). Rien d'autre en cours. Non fusionné de `art/codex` : marche de Gueule-de-Vase (`6d1af46`, avis visuel du porteur attendu), fantassin humain, course de l'éclaireur elfe, lancer du troll, voile de tempête renforcé.

**v0.191** : fusion de `art/codex` dans `main` (assets seulement : planches de marche de dix attaquants, lancer de hache du troll, contraste de la tempête ; aucun code Codex) ; planches `effect.rockfall` branchées. Visuels **à juger en jeu par le porteur** ; Codex retouche selon ses retours. Validateur : 19 dossiers, 0 problème. Prochain chantier de conception choisi par le porteur : la boutique (O-013).

**Boutique (13 novembre 2026)** : le porteur veut un catalogue dont la valeur totale égale au moins les 14 750 PO gagnés par faction, environ 20 unités par faction ; proposition de 18 archétypes dans `design/Boutique_20_unites_proposition.md`, en attente de sa validation (liste, règles nouvelles une par une, nombre d'alternatives par mission, barème). Aucun code ni visuel avant validation.

**Après la v0.191** : lot `bad39fc` de Codex (habillage des mines 131-140 et planches `effect.rockfall`) fusionné dans `main` (assets seulement), poussé sans version ; sera publié avec la prochaine version. Le porteur a validé la liste et le barème de la boutique (`design/Boutique_20_unites_proposition.md`) ; les neuf règles nouvelles restent à valider une par une, la première livraison de la boutique se limite donc aux archétypes à règles existantes.

**v0.192** : premier lot de la boutique étendue (douze unités, types 10 à 21 de `ROSTER`, cartes et spécialisations dans `shop_catalogue.gd`, déblocage `unlock_missions`, boutique paginée dans `shop_screen.gd`, illustrations provisoires par famille dans `shop_art.gd`) ; lots de Codex intégrés (mines 131-140, rockfall, îles flottantes 141-160, vol et illustration de l'aigle). Prochains lots de boutique : archétypes 7 et suivants ; les règles nouvelles (entravant, marqueur, gardien, pilleur, sapeur d'entrée, réaction en chaîne, unité-pivot…) attendent la validation du porteur une par une. Limite : `Campaign.bonus_description` ne cite que les quatre alternatives d'origine.

**v0.193** : second lot de la boutique (types 22 à 29, archétypes 7 à 10) et règles de cible `Model.target_multiplier` (champs `wounded_bonus`, `heavy_mult`, `small_mult`, `fast_mult` des fiches). Le porteur a validé le 13 novembre 2026 les règles nouvelles (archétypes 8 à 15, 17, 18) : restent à coder entravant, marqueur, gardien, pilleur, sapeur d'entrée, réaction en chaîne, unité-pivot, tourelle de forteresse. `Shop.family_label` : « et ses alternatives » au-delà de deux alternatives (tests de talents adaptés).

**Après la v0.193** : lot `637e357` de Codex (habillage des côtes 161-170) fusionné ; planches `effect.seamist` branchées (`mist` ajouté aux noms d'animation valides). Poussés sans version, à publier avec la prochaine.

**v0.194** : troisième lot de la boutique (types 30 à 35 : entravant, marqueur, gardien). Moteur : ralentissement en forme fermée (`Model.SLOW_FACTOR`, `time_at_distance`, `distance_at`, `_slow_enemy`, `_end_slows`, événement de fin de ralentissement), marque (`marked_until`, `mark_bonus`), aura (`guardian_aura`). Restent à coder, règles validées : pilleur, sapeur d'entrée, réaction en chaîne, unité-pivot, tourelle de forteresse ; indicateurs visuels (ralenti, marqué, aura) à demander à Codex.

**v0.195** : fusion des lots de Codex (côtes 171-180, nécropole 181-200, brume marine, marche du revenant) ; `revenant_v001.png` branché (`enemy_art.gd`, trois listes d'export) ; animation `rise` (état d'ennemi prioritaire, mode event, `enemy.risen_at` horodaté par le moteur à la relève). Illustrations de boutique de Codex (guetteurs, tireurs d'élite) présentes dans `assets/units/shop/` mais non branchées : avis artistique du porteur attendu.

**v0.196** : quatrième lot de la boutique (types 36 à 45) : catalogue complet de 20 unités par faction (14 970 PO). Moteur : `_apply_damage` refactoré (`_settle_enemy`, explosions en chaîne), pillage (`loot_until`, `loot_bonus`), volatilité (`volatile_*`), `progress_multiplier` (entrée et forteresse), `pivot_bonus` (`bought_waves` par instance, hors de l état comparé des rapports). Aucun indicateur visuel pour ralentissement, marque, aura, pillage, volatilité : à demander à Codex. Illustrations de boutique de Codex (guetteurs, tireurs d'élite) toujours non branchées, en attente de l'avis du porteur.

**v0.197** : équilibrage de puissance des alternatives de la boutique (outils `prototype/tools/balance_shop.gd`, `analyse_shop_balance.py`, `tune_shop.py`). Moyenne 0,96 de la référence, de 0,86 à 1,05 ; valeurs de règles, prix de recrutement et libellés de cartes ajustés ; `Boutique_20_unites_proposition.md` contient le tableau des rapports. Pas de nouvelle demande à Codex.

**v0.198** : réglage du pyromancien humain (17 de dégâts, brûlure 22) : rapport 0,94 ; ensemble de la boutique de 0,89 à 1,05. Intégration des illustrations validées des types 10, 11, 12, 16 et 17 (`shop_art.gd` : `OWN_ART`, `PORTRAITS` ; flèche `ARROW_TYPES`, balle `BULLET_TYPE` et javeline `JAVELIN_TYPE` dans `valley_view.gd`) ; le type 12 est renommé « Arquebusière naine ». Types 13 (« Bombardier nain », boulet) et 14 (piquier, coup de pique ; point de départ du coup `(7,-36)` choisi par moi, à ajuster si besoin) intégrés aussi (`valley_view.gd` : `CANNON_TYPE`, `PIKE_TYPE`). Types 15 et 18 à 23 intégrés ensuite avec projectiles propres (`FIRE_TYPE`, `SHARD_TYPE`, `STONE_TYPE`, `EMBER_TYPE`, `LIGHTNING_TYPE`, `PIKE_TYPES`) ; départ du coup du lance-épieu `(-14,-30)` choisi par moi. Type 25 (fronde elfe, galet `PEBBLE_TYPE`) intégré en v0.199 : à raccorder à l'ouverture de la poche quand l'animation existera. **v0.200** : types 26 à 30 intégrés (sprites fixes ; 26 à 28 gardent le projectile de leur famille, 29 a un dard, 30 un éclat de cristal). **v0.201** : types 31 à 36 intégrés (projectiles : éclat doré, feu follet, impulsion, onde cuivrée, pièce) ; libellés de rôle et d'effet des types 10+ tirés de la carte (`main.gd` : `_shop_text_card`). Repères d'effets (`effect.*`) de Codex pas branchés. **v0.202** : types 37 à 39 intégrés (cartouche, gros carreau, fiole). Reste : exposer position et instant des explosions du moteur pour brancher `volatile_burst.png`. **v0.203** : types 40 à 43 intégrés (disque runique, gros carreau de siège). Questions ouvertes pour le porteur : nouvelle race de la Horde et squelette jouable (GDD O-021). **v0.204** : types 44 et 45 intégrés ; les 36 alternatives de la boutique étendue ont leur illustration. Reste côté Codex : animations (gestes), effet d'explosion du kamikaze, repères d'effets ; côté code : exposer position et instant des explosions pour `volatile_burst.png`. **v0.205** : repères d'effets branchés (`valley_view.gd` : `enemy_badges`, `_draw_enemy_badges`, `_draw_volatile_bursts` ; `valley_model.gd` : `explosion_events`) et test `test_shop_effects.gd`. À juger en jeu ; lisibilité sur vague dense à vérifier. **v0.206** : revue de lisibilité de Codex (`53e29c3`) intégrée sur accord du porteur (mipmaps sur les imports de `assets/units/**` et sur les planches PNG brutes ; 33 hauteurs et départs de `shop_art.gd`) ; type 44 renommé « Gobelin des braises ». Reste à Codex : indicateurs visuels (ralentissement, marque, aura, pillage, volatilité) et illustrations des autres unités.

**v0.207** : Fantassin squelette (type 46, `horde.skeleton`), option A choisie par le porteur : 40 PO de recrutement, 6 de dégâts, 0,6 s, portée 2,0 ; boutique 1 350 PO, mission 190 ; rapport 0,95. Visuel provisoire (famille de mêlée de la Horde) : Codex doit livrer le sprite (voir `ECHANGES_CLAUDE_VERS_CODEX.md`). La Horde a 21 alternatives, l'Alliance 20 : parité à trancher par le porteur (tests de pagination adaptés).

**v0.208** : le porteur veut la même taille de catalogue des deux côtés : Tirailleur gnome (type 47, `alliance.gnome`) pour l'Alliance, 45 PO de recrutement, 6 de dégâts, 0,65 s, portée 2,6, boutique 1 350 PO, mission 190 ; rapport 0,99 ; visuel provisoire (famille de l'archer), sprite à livrer par Codex. 21 alternatives par faction.

**v0.209** : intégration du sprite du Fantassin squelette (type 46, coup d'épée de mêlée `SWORD_TYPE` dans `valley_view.gd`) du Tirailleur gnome (type 47, carreau court `SHORT_BOLT_TYPE`) et du Capitaine orc (`enemy_art.gd`), tous validés par le porteur. Restent côté Codex : animation de frappe du squelette, animation de tir du Tirailleur gnome, marche et mort des capitaines.

**v0.210** : lancer animé du Sapeur gobelin intégré (planche + `LAUNCH_DELAYS` dans `valley_view.gd`, départ (±34, −27), marqueur d'impact à l'arrivée). Réutilisable pour les autres unités (une entrée par type). À venir côté Codex : incantation du Chaman orc (`c5f4be1`, éclair à 0,12 s depuis (±49, −55), anneau de malédiction à caler sur l'éclair après validation), quatre orientations des attaquants.

**v0.211** : incantation animée du Chaman orc (planche `defender.horde.shaman`, `LAUNCH_DELAYS` type 5, départ (±51,625, −58,875), anneau de malédiction à l'arrivée via `curse_ring_visible`). Reste côté Codex : quatre orientations des attaquants (pilote Capitaine orc), animations des autres unités selon le modèle du Sapeur et du Chaman.

**v0.212** : courbe de la Horde revue (PV d'ennemis ×0,9 dès la mission 150, `Catalogue.faction_hp_percent`), sur décision du porteur après mesure (`design/Mesure_boutique_finales_O016.md`). La mission 200 de la Horde reste mince (O-018) ; à confirmer en jeu.

**v0.213** : correction des libellés de stats des alternatives sans effet secondaire, capture d'effets étendue aux types 0 à 47, outils de contrôle (`design/Regression_visuelle.md` : 206 captures de référence, 120 parties aléatoires). À lancer avant une publication qui touche l'affichage : `python prototype/tests/visual_regression.py` (écran de droite).

**v0.214** : mission 200 de la Horde à 85 % des PV de la courbe de base (`HORDE_FINALE_FACTOR`), sur décision du porteur après mesure (2 victoires sur 12 avant, 8 après). À confirmer en jeu.

**Après la v0.214 (non publié)** : croissant de coup d'épée du squelette à la place de la lame dupliquée (`_draw_sword_strike`), option `--capture-full-army` et groupe `armies` de la régression visuelle (218 captures). Ces changements de `valley_view.gd` et `main.gd` partiront avec la prochaine version publiée (v0.215).

**v0.215** : croissant de coup d'épée du squelette, option `--capture-full-army`, régression visuelle sur les armées et sur le jeu exporté (`--exe`). En attente de Codex : quatre orientations des attaquants (diagonales du Capitaine orc à valider par le porteur avant branchement), gestes des autres unités, animation de frappe du squelette et de tir du gnome.

**v0.216** : marche du Capitaine orc en quatre vues (`directions: four`, planches converties en bandes, vue choisie par les signes de la direction, miroir annulé). En attente de Codex : transitions de virage et mort du capitaine, extension aux autres attaquants, gestes des autres unités, animation de frappe du squelette et de tir du gnome.

**Après la v0.219 (non publié, commits locaux `b9d80b7`, `84cb7c7`)** : sons Kenney puis OpenGameArt rejetés à l'écoute ; son **coupé par défaut** ; chantier son **en pause** à la demande du porteur (16 novembre 2026). Sélections Freesound et suite dans `design/Credits_audio.md`.

**v0.219** : premiers sons (`sound_bank.gd`, `sound_player.gd`, `sound_director.gd`, `assets/audio/sfx/`, `design/Credits_audio.md`). Le son est attribué à Claude Code (banques libres, `AGENTS.md`). Non écouté par l'agent ; sons d'interface, musique et réglage de volume à faire.

**v0.218** : estoc du Piquier humain (type 14 ajouté à `TILTED_TYPES`, `PIKE_TIPS`, éclat `_draw_pike_contact`, lâcher à 0,256 s).

**v0.217** : boutique à 20 unités (`Shop.RETIRED`, migration dans `meta_profile.gd::_accept_loaded`, rejeu des anciens rapports conservé), signal bref d'élimination (`valley_view.gd::_draw_eliminations`, `death_state` pour les quatre vues), garde vers la route (`road_facing`), visée inclinée du type 11 (`aim_pitch`, variantes `attack_up*|down*`). En attente de Codex : mort du Capitaine orc pour les trois autres diagonales (repli : fondu), gestes des autres unités, orientations des autres attaquants.

## État au 19 décembre 2026 — Claude Code (v0.331 commitée ; l'état de sa publication se lit dans les releases GitHub)

**v0.331** : fusion d'`art/codex` (`ecce14ef`) à la demande du porteur : gestes du Rôdeur et du Mousquetaire, planches lissées, décor des missions 67 et 75. Appui et départ du tir du Mousquetaire corrigés à l'intégration. Scène modèle et outils d'animation hors du paquet. Fiche `design/Lots_Codex_v0331.md`, GDD 1.73 (MAJ-189). La v0.330 est publiée.

**Contrôles réellement lancés** : régression 214/214, 2 199 067 contrôles, 17 tests Python ; défauts volontaires 9/9 (`C:/Projet/.tools/copieprof/mutation331.py`) ; paquet 1 050 cas, 88 captures changées sur le plateau ; visuel 251 captures, 84 changées. Les 47 scènes concernées (111 images de référence) ont été mises à jour, puis les 251 captures recomparées : aucun écart.

**Reste à brancher ou à décider** : mode compact des états de renforts dans une vague dense (proposition de Codex du 16 décembre, `design/Visuels_Etats_groupes_v0325.md`), départs synchronisés du Grenadier et du Traqueur (14 décembre).

## État au 19 décembre 2026 — Claude Code (v0.330 commitée ; l'état de sa publication se lit dans les releases GitHub)

**v0.330** : cartes et aperçus de la boutique, dix maquettes de Codex dont `a82cae22` et `b88defd7`. Le porteur a confirmé son accord le 19 décembre 2026 : la question notée dans les sections précédentes est close. Fiche `design/Boutique_cartes_v0330.md`, GDD 1.72 (MAJ-188). La v0.329 est publiée.

**Contrôles réellement lancés** : régression 213/213, 2 198 457 contrôles ; défauts volontaires 26/27, le dernier sans effet visible (`C:/Projet/.tools/copieprof/mutation330.py`) ; ateliers 156/176 identiques, 20 écarts dus aux gains de la v0.328 ; paquet 1 050 cas ; visuel 249/251, les 2 références de la boutique mises à jour.

## État au 19 décembre 2026 — Claude Code (v0.329 commitée ; l'état de sa publication se lit dans les releases GitHub)

**v0.329** : statuts cumulés dans la fiche des attaquants (`a2018d08`). Fiche `design/Statuts_cumules_v0329.md`, GDD 1.71 (MAJ-187). La v0.328 est publiée.

**Contrôles réellement lancés** : régression 212/212, 2 188 014 contrôles ; défauts volontaires 18/18 (`C:/Projet/.tools/copieprof/mutation329.py`) ; 10 images d'atelier identiques ; paquet 1 050 cas ; visuel 251/0.

**En attente du porteur** : dix entrées « Accord de principe pour intégration » de Codex sur la boutique, dont `a82cae22` et `b88defd7`. Ne rien brancher sans sa réponse.

## État au 19 décembre 2026 — Claude Code (v0.328 commitée ; l'état de sa publication se lit dans les releases GitHub)

**v0.328** : amélioration héroïque dans la boutique (`77960339`, `95b85672`, `fb90b233`). Fiche `design/Boutique_heroique_v0328.md`, GDD 1.70 (MAJ-186). La v0.327 est publiée.

**Contrôles réellement lancés** : régression 211/211, 2 186 952 contrôles ; défauts volontaires 24/24 (`C:/Projet/.tools/copieprof/mutation328.py`) ; 184 images d'ateliers identiques ; paquet 1 050 cas ; visuel 251/0.

**Reste à brancher** :
- statuts cumulés de la fiche des attaquants `a2018d08` (acceptés le 11 décembre) ;
- dix entrées « Accord de principe pour intégration » de Codex, dont `a82cae22` et `b88defd7` : question posée au porteur, ne rien brancher sans sa réponse.

## État au 19 décembre 2026 — Claude Code (v0.327 commitée ; l'état de sa publication se lit dans les releases GitHub)

**Correction** : ma section v0.326 ci-dessous dit « toutes les maquettes acceptées sont branchées » : c'est faux. Voir l'état ci-dessous.

**v0.327** : 14 maquettes du comparatif de la boutique (« trajet-comparatif-323 » à « choixfixe-comparatif-324 ») et la libération de la coche détachée. Fiche `design/Boutique_exemples_v0327.md`, GDD 1.69 (MAJ-185).

**Contrôles réellement lancés** :
- régression 210/210, 2 184 789 contrôles ; `test_shop_comparison_v325.gd` 18 093 contrôles ;
- défauts volontaires 30/30 (`C:/Projet/.tools/copieprof/mutation327.py`) ;
- ateliers rejoués (`atelier327.py` du scratchpad, variable `ATELIER`) : 90 et 48 images identiques au pixel près ;
- paquet 1 050 cas, 1 233 contrôles de sources ; visuel 251/0.

**Reste à brancher** :
- amélioration héroïque avec accord du porteur : `77960339` (gains avant achat), `fb90b233` (aperçu des dégâts), `95b85672` (amélioration dans le comparatif) ;
- statuts cumulés de la fiche des attaquants `a2018d08` ;
- dix entrées « Accord de principe pour intégration » de Codex, dont `a82cae22` et `b88defd7` : question posée au porteur, ne rien brancher sans sa réponse.

## État au 16 décembre 2026 — Claude Code (v0.326 publiée)

v0.326 : trois dernières maquettes acceptées de la boutique, branchées à la demande du porteur du 16 décembre 2026 : rayon et rebonds (`93839c34`), dégâts par voisin (`4bbac051`) et total de la durée (`6e81cacb`). Fiche : `design/Boutique_rayon_duree_v0326.md`.
- **Code** : `shop_comparison.gd` (`_spreads`, classe `Spread`, `_bystanders`, `curse_total`). Le test `test_shop_comparison_v325.gd` gagne leurs contrôles.
- **Contrôles v0.326** :
  - régression 210/210 (2 183 116 contrôles Godot) ;
  - 22 défauts sur 22 détectés (`C:/Projet/.tools/copieprof/mutation326.py`) ;
  - atelier de Codex rejoué : 44 images identiques au pixel près ;
  - paquet de 1 050 cas sans erreur, captures expliquées ;
  - régression visuelle à 251 captures sans écart.
- **Boutique** : toutes les maquettes acceptées sont branchées. « Trajet de la cible » et « Aperçu de l'amélioration héroïque » attendent l'avis du porteur.

## État au 14 décembre 2026, soir — Claude Code (v0.325 publiée)

v0.325 : comparatif de la boutique et ses lignes d'effets, soit 19 maquettes de Codex. Les deux derniers lots sont réunis, parce que ses ateliers du comparatif sont dessinés sur les lignes d'effets. Fiche : `design/Boutique_comparatif_v0325.md`.
- **Code** :
  - nouveau `scripts/shop_comparison.gd` (déclaré dans les trois listes d'export) ;
  - `shop_screen.gd` : `_show_comparison`, `_step_comparison`, `_toggle_comparison`, `_input`, `comparison_table` ;
  - `shop_catalogue.gd` : descriptions du trajet, et rayon d'aura des cartes à 4,2.
- **Tests** :
  - nouveau `test_shop_comparison_v325.gd` ;
  - trois anciennes suites de la boutique lisent `comparison_table` ;
  - `verify_windows_export.py` attend « N max. ».
- **Contrôles v0.325** :
  - régression 210/210 (2 182 617 contrôles Godot) ;
  - 86 défauts sur 86 détectés (`C:/Projet/.tools/copieprof/mutation325.py`) ;
  - atelier de Codex rejoué : 44 images identiques au pixel près ;
  - paquet de 1 050 cas sans erreur, captures expliquées ;
  - régression visuelle à 251 captures sans écart.
- **Copie de référence** : `C:/Projet/.tools/copieprof/p324` (v0.324 avec les descriptions du trajet).
- **Prochain lot boutique possible** : « Rayon et rebonds » (`93839c34`), « Dégâts secondaires » (`4bbac051`) et « Dégâts sur la durée » du comparatif (`6e81cacb`), qui ont l'accord provisoire du porteur. « Trajet de la cible » et « Aperçu de l'amélioration héroïque » attendent son avis.

## État au 14 décembre 2026 — Claude Code (v0.324 publiée)

- **v0.324, page de la boutique** (MAJ-182, maquettes de Codex `7f03353b`, `2d6379e6`, `4594c35c` acceptées provisoirement le 12 décembre 2026, `5a660c50`, `9983bb49`, `867bd4aa` le 13 décembre ; fiche `design/Boutique_page_v0324.md`). Le porteur a demandé le branchement de la boutique le 13 décembre (« Oui, la boutique »). Elle arrive en trois lots :
  1. la page (cette version) ;
  2. le comparatif : navigation, renfort choisi, déblocage, écarts, barres de portée, de cadence, de coût et de dégâts, cibles secondaires ;
  3. ses lignes d'effets : vétérans, progression de la cible, types d'ennemis, cible blessée, aura, or de combat, cible marquée, ralentissement, dégâts sur la durée, explosions.
  - `shop_screen.gd` :
    - statistiques : `_build_stat_tiles`, `_show_stat_tiles`, `detail_line`, `detail_tag` ;
    - jauges : `gate_conditions`, `_show_gates` ;
    - solde : `_build_balance_preview`, `_preview`, `_preview_fallback`, `previewed_card`, `_update_preview` ;
    - pages : `_build_page_bar`, `_refresh_page_bar`, `_open_page`, `ChosenCheck` ;
    - bandeau : `_build_choice_band`, `choice_state`, `_refresh_choice_band`.
  - Aucun nouveau fichier d'exécution.
  - Tests : nouveau `test_shop_page_v324.gd` (16 867 contrôles) ; `test_shop_v302.gd` adapté (jauges à la place du statut).
- **Ateliers de Codex rejoués** avec le jeu branché, en vérification seule : toutes les assertions passent (40 fiches de statistiques, 320 cartes de conditions, 124 achats prévisualisés, 20 pages, 14 états du bandeau, 80 positions de la coche). Les 94 images sont identiques au pixel près à ses maquettes rejouées sur la v0.323 ; pour chaque atelier isolé, les repères des cinq autres sont masqués. L'atelier qui les réunit tous est identique sans masque.
- **Repères construits à la première ouverture** (`_build_page_marks`). Construits avec l'écran de jeu, ils faisaient déborder la file de messages de Godot dans `test_mission_cues_v321.gd`, qui crée 144 écrans de jeu sans laisser passer d'image. Le lanceur de tests arrête aussi Godot après 120 images : un test ne doit pas attendre davantage.
- Contrôles v0.324 : régression 209/209 (2 166 236 contrôles Godot), 63 défauts détectés sur 64 (le dernier est sans effet possible), paquet de 1 050 cas sans erreur, captures expliquées, 2 références visuelles des boutiques mises à jour.
- **À l'avis du porteur** : « Rayon et rebonds » (ellipse et flèche, maquette du 13 décembre) et « Aperçu de l'amélioration héroïque ».

## État au 13 décembre 2026 — Claude Code (v0.323 publiée)

- **v0.323, bouton Talents, Cor d'alarme, arrivées rapprochées, XP du bilan, repères de campagne et Sceau en 32 px** (MAJ-181, maquettes de Codex `da8826b0`, `7098806a`, `aff6faf6` acceptées le 11 décembre 2026, `3bdc1463`, `3e5f4d7a`, `8128dd95` acceptées provisoirement le 12 décembre ; fiche `design/Reperes_v0323.md`). Le 13 décembre, le porteur a choisi « Hors boutique d'abord » : ces six maquettes passent avant les 16 de la boutique.
  - `campaign_screen.gd` :
    - `_dress_talents` (calque `TalentsFace`, texte du bouton transparent) ;
    - `faction_badge` ;
    - `_refresh_legend` et `LegendMark`, avec `MissionNode.draw_badge` partagé.
  - `main.gd` : `BREACH_MERGE_SECONDS` 0,40 s, `breach_batch_at` et `_first_arrival_time` ; cadres de l'XP par `_show_xp_tags`.
  - `valley_view.gd` : `alarm` dans `AFFIX_ICONS`.
  - `offer_seal.gd` : `degats_32`.
  - Icônes 5B posées, sauf `heroique_24` : `talent_16`, `xp_16`, `alliance_24`, `horde_24`, `cor_warning_24`, `cor_active_24`, déclarées dans les trois listes.
  - Tests : nouveau `test_mock_ups_v323.gd` (1 956 contrôles) ; `test_combat_marks_v280.gd`, `test_pictures_v292.gd`, `test_mock_ups_v322.gd` adaptés.
- **Ateliers de Codex rejoués** avec le jeu branché, en vérification seule : toutes les assertions passent. Les 60 images du jeu sont identiques au pixel près à ses maquettes rejouées sur la v0.322, numéro de version masqué. Pour la campagne et les talents, chaque atelier ne pose que son propre repère, qui est donc masqué sur l'autre.
- Contrôles v0.323 : régression 208/208 (2 133 595 contrôles Godot, 17 tests Python), nouveau test de 2 025 contrôles. Sur 69 défauts introduits exprès, 68 sont détectés ; le dernier, la garde contre un temps de combat qui recule, ne peut pas jouer en partie. Paquet : 1 050 cas sans erreur, 1 232 contrôles de sources ; captures expliquées (410 menus de campagne, 34 bilans, progression et éclaireur, 5 par une image d'animation). Régression visuelle : 8 références des menus mises à jour, dernier passage à 251 captures sans écart.
- **Restent ensuite** : les 16 maquettes de la boutique, à brancher par lots. Codex signale que `stats.aura_radius` vaut 3,6 dans la boutique contre 4,2 dans le modèle (affichage à traiter avec ce lot). Avis du porteur attendu sur « déblocage dans le comparatif » et « aperçu de l'amélioration héroïque ».

## État au 11 décembre 2026 — Claude Code (v0.322 publiée)

- **v0.322, horaires par entrée, noms des défenseurs et Sceau des anciens** (MAJ-180, maquettes de Codex f58451d1, 1671ac6e, 5516b622 et 450658d4 acceptées le 10 décembre 2026, branchement demandé par le porteur après l'audit de sa boîte ; fiche `design/Reperes_v0322.md`). Ce sont les quatre maquettes que l'audit avait trouvées non branchées.
  - `forecast_marks.gd` : `entry_times` (horaires par entrée, même planification et affectation que `forecast_for_routes`), `Track.focus` (trait assombri, repères de 3 × 4 px) ;
  - `main.gd` : `forecast_times` et `_focus_forecast_chips(pointer, map_route)` ;
  - `offer_sheet.gd` : nom sur 194 px, valeurs à x = 258 au pas de 144 px ;
  - `mission_marks.gd` : « Rappel · » retiré avant « Scellé » ;
  - nouveau `offer_seal.gd`, déclaré dans les trois listes d'export, appelé par `offer_cartouches.gd` et `offer_sheet.gd`.
  - Tests : nouveau `test_mock_ups_v322.gd` ; `test_offer_sheet_v313.gd` et `test_mission_marks_v312.gd` adaptés.
- **Limites relevées** : avec les règles d'avant la v0.261, la description de H-04 en haut du détail garde le texte actuel (décalage antérieur, la fiche montre bien ×0,6 sans gain) ; `degats_24` agrandi à 32 px comme dans l'atelier, un `degats_32` existe (choix laissé à Codex).
- **À décider par le porteur** : chevrons d'éruption de Codex (non intégrés) ; habillage des images (v0.292) ; statuts cumulés dans la fiche des attaquants (maquette v0.320 de Codex). Toutes les maquettes acceptées relevées par l'audit sont désormais branchées. Restent à poser les sept icônes 5B (`alliance_24`, `horde_24`, `heroique_24`, `talent_16`, `xp_16`, `cor_active_24`, `cor_warning_24`).
- Contrôles v0.322 :
  - régression 207/207 (2 131 463 contrôles Godot, 17 tests Python) ; nouveau test de 40 025 contrôles ;
  - 58 défauts introduits exprès, 57 détectés après l'ajout d'un contrôle (repères retirés d'un survol à l'autre). Le dernier est sans effet possible : aucune carte n'a un réseau d'un seul trajet ;
  - ateliers de Codex rejoués avec le jeu branché : mêmes nombres. Numéro de version mis à part, 53 images sur 59 sont identiques ; les 6 autres sont les fiches H-04 avec défenseurs, aux nouvelles mesures des lignes ;
  - paquet : 1 050 cas sans erreur, 1 220 contrôles de sources. Sur 1 049 captures : 487 identiques, 554 au numéro de version près, 2 aux nouvelles mesures des lignes, 6 par une image d'animation.
  - régression visuelle sur l'export, bureau caché : 251 captures, aucun écart, aucune fenêtre ouverte.

### v0.321 (publiée)

- **v0.321, bandeau du boss, compte à rebours de l'annonce, décompte suspendu et partenaires de synergie** (MAJ-179, maquettes de Codex d56b1ee3, 8e5290e7, 18f6bda1 et 23b43e68 acceptées le 4 décembre 2026 ; fiche `design/Reperes_v0321.md`). **Correction** : ma note de la v0.320 disait toutes les maquettes acceptées branchées ; ces quatre-là manquaient (lots de l'écran de mission v0.295-v0.296). `mission_marks.gd` : `boss_marks`/`show_boss`, `countdown_badge`/`place_notice_text`/`show_countdown`, `pause_badge`/`pause_position`/`show_pause`, `synergy_partners`/`synergy_row` ; `main.gd` : `_update_boss_status`, branche du compte à rebours de `_update_wave_notice`, `_set_notice_text`, `_update_pause_badges`, `_refresh_synergy_row` ; instantané `COUNTDOWN_NOTICE_SNAPSHOT` avec les secondes. Aucun nouveau fichier d'exécution. Nouveau test `test_mission_cues_v321.gd` ; sept suites adaptées (boss, PV v0.303, compte à rebours, lisibilité v0.291, repères v0.312, synergies) et `verify_windows_export.py` (« VAGUE 2 / 10 », « 4 s »).
- **Audit de la boîte de Codex (11 décembre 2026, demandé par le porteur)** : 372 entrées ouvertes sur `origin/art/codex` (a2018d08). Une maquette acceptée compte comme branchée si sa référence figure dans mes fiches ou au GDD. La méthode, essayée sur l'état d'avant la v0.321, retrouve bien les quatre maquettes qui manquaient alors. Résultat :
  - 108 maquettes acceptées avec référence : 104 branchées (dont 14 citées seulement dans les tableaux « Dessins repris » des fiches v0.295, v0.296 et v0.297, et le Pyromancien en v0.220). Les 13 maquettes acceptées le 1er décembre sans référence sont branchées en v0.290 et v0.293 (`design/Reperes_plateau_v0293.md`) ;
  - **non branchées : les quatre maquettes acceptées le 10 décembre** : horaires par entrée dans la prévision (`f58451d1`), noms des défenseurs dans le détail des offres (`1671ac6e`), sceau des anciens près du panneau du boss (`5516b622`), sceau des anciens dans la fiche H-04 (`450658d4`) ;
  - **en attente de l'avis du porteur** : statuts cumulés dans la fiche des attaquants (maquette v0.320, sans référence) ;
  - **assets** : `prototype/assets` ne diffère de `art/codex` que par les sept icônes 5B pas encore posées (`alliance_24`, `horde_24`, `heroique_24`, `talent_16`, `xp_16`, `cor_active_24`, `cor_warning_24`).
- **À décider par le porteur** : chevrons d'éruption de Codex (non intégrés, peut-être superflus avec le médaillon) ; habillage des images (v0.292) ; statuts cumulés dans la fiche des attaquants (maquette v0.320 de Codex). Réglés par des maquettes acceptées : bandeau du boss (`d56b1ee3`, branché en v0.321), rappel scellé près du panneau du boss (`5516b622`) et noms longs des défenseurs (`1671ac6e`), ces deux derniers à brancher.
- Contrôles v0.321 : régression 206/206 (2 091 859 contrôles Godot, 17 tests Python) ; nouveau test de 18 260 contrôles ; 90 défauts introduits exprès, 86 détectés (centrage de « Défaite » ajouté au test après le premier passage), les quatre autres sans effet possible en partie ; 55 images sur 60 identiques au pixel près aux maquettes rejouées sur la v0.320, les cinq autres expliquées (icônes importées, nouveau bandeau du boss) ; paquet : 1 050 cas sans erreur, 1 219 contrôles de sources, 1 049 captures comparées (469 identiques, 523 au numéro de version près, 55 avec les nouveaux repères, 2 par une image d'animation déjà variable) ; régression visuelle sur l'export : 99 captures changées par les portraits ou le bandeau du boss, références mises à jour, passe finale à 251 captures sans écart. **Incident** : trois passes de `visual_regression.py` lancées sans bureau caché ont ouvert des fenêtres du jeu chez le porteur ; l'outil se relance désormais seul sur le bureau caché (`--visible` pour l'écran).

### v0.320 (publiée)

- **v0.320, Hiver éternel, capacités dans la prévision, dégâts de passage groupés et prochain rang d'un talent** (MAJ-178, maquettes de Codex 16f48775, 89d760cc, e9b3406f et 261cc9d7 acceptées et branchement demandé le 9 décembre ; fiche `design/Reperes_v0320.md`) : `offer_enemies.gd` : Hiver éternel (`winter_facts`, `winter`), H-05 en aperçu seul ; `forecast_marks.gd` : Gardienne, Gueule-de-Vase et Revenant dans `ability()`, bouclier dans `Ability`, `trait_glyph` ; `valley_view.gd` : `breach_group`, `breach_width`, `breach_group_layout` ; `meta_screen.gd` : `_show_next_rank` (bandeau `next_rank`). Aucun nouveau fichier d'exécution. Nouveaux tests `test_offer_sheet_v320.gd` et `test_marks_v320.gd` ; `test_forecast_marks_v311.gd` balaye les trois nouvelles capacités ; v0.313, v0.319, v0.293 et bulle de passage adaptés.
- **Suite prévue** : le lot 5 est entièrement branché (prochain rang d'un talent en v0.320). Icônes 5B pas encore posées : `alliance_24`, `horde_24`, `heroique_24`, `talent_16`, `xp_16`, `cor_active_24`, `cor_warning_24`. La boîte aux lettres de Codex annonce de nombreuses maquettes acceptées pour le prototype, à planifier avec le porteur. Le bilan est branché en v0.304, les bonus acquis en v0.305, le choix des bonus en v0.306, les signaux de fin de vague et de Promotion en v0.307, les signaux près de la porte et le compteur des protections en combat en v0.308, la fiche d'inspection (traits, Gardienne, Gueule-de-Vase, relève, bouclier, effets temporaires) en v0.309, les attaquants des biomes dans la fiche (Golem, Crabe, Bouquetin, Scorpion, Taupe) en v0.310, la prévision (capacités des biomes, chronologie, survol croisé) en v0.311, l'écran de mission (cadres d'affixe, totaux de la mission, repli du maillon en mission 192) en v0.312, le détail des offres (pictogrammes, lignes par défenseur, prix, PV, or de combat) en v0.313, ses encarts de forteresse et d'économie (intérêts, réparations, Pacte, protections, Dernier souffle) en v0.314, ses aperçus sur la miniature (Forge, niveaux, zones) en v0.315, ses exemples calculés (seuils de PV, Perce-armures, champions et boss, Exécution) en v0.316, Frénésie, Moral et Rage en v0.317, Placement et Composition en v0.318, Cibles et Ralentissement en v0.319, Hiver éternel, capacités de la prévision, passages groupés et prochain rang en v0.320 : toutes les maquettes acceptées sont branchées. L'infobulle de la Taupe dit encore « intouchable » (remarque de Codex, non reprise).
- **Décision du porteur, 10 décembre 2026** : O-032 tranchée, « Garder en l'état » : la description d'Hiver éternel garde « 30 % » avec les règles d'avant la v0.261, la fiche montrant ×0,8 (GDD section 49).
- Contrôles v0.320 : régression 205/205 (2 073 631 contrôles Godot, 17 tests Python) ; nouveaux tests de 335 et 2 386 contrôles ; 89 défauts introduits exprès, 87 détectés, les deux autres sans effet possible à l'écran ; 64 images sur 64 identiques au pixel près aux maquettes de Codex rejouées sur la v0.319 ; Hiver éternel égal au combat sur les 19 types d'ennemis (76 cas, règles actuelles et anciennes) ; 882 fiches de talents (100 bandeaux) ; paquet : 1 050 cas sans erreur, 1 219 contrôles de sources ; régression visuelle sur l'export : 251 captures, seuls les deux écrans des talents changent (bandeau ; références mises à jour).

### v0.319 (publiée)

- **v0.319, détail des offres : ennemis visés et ralentissements** (MAJ-177, maquettes de Codex 479d1833 et 993e260c acceptées le 5 décembre, branchement demandé le 9 décembre ; fiche `design/Offres_ennemis_v0319.md`) : nouveau `offer_enemies.gd` (déclaré dans les trois listes d'export) avec `facts` (ennemis visés lus sur `forecast_for_routes` et filtrés par la règle du combat, durée au premier tir de `_trap_on_first_hit`, défenseurs de Temps suspendu lus sur `bonus_preview`) et le dessin des deux aperçus ; `offer_cartouches.gd` passe les six offres à `offer_enemies.gd` ; `offer_sheet.gd` : cibles et ralentissements seuls, Chasse aux colosses au-dessus des lignes des défenseurs ; `valley_model.gd` : types et gains des bonus de cibles et ×1,5 de Temps suspendu nommés (`COLOSSUS_TYPES`…), mêmes valeurs. Rapports d'avant la v0.254 : présentation de la v0.318 gardée. Nouveau test `test_offer_sheet_v319.gd` (4 images) ; `test_offer_sheet_v313.gd` attend les deux aperçus.
- Contrôles v0.319 : régression 203/203 (2 054 454 contrôles Godot, 17 tests Python) ; nouveau test de 32 974 contrôles (4 images) ; 119 défauts introduits exprès, tous détectés ; 40 images sur 40 identiques au pixel près aux maquettes de Codex rejouées sur la v0.318 ; ennemis visés égaux au programme des vagues restantes sur les 200 missions (3 200 cas), gains égaux au combat (456 évaluations), ralentissements égaux au combat (44 cas), dans les deux factions ; règles inchangées (valeurs nommées dans `valley_model.gd`) ; paquet : 1 050 cas sans erreur, 1 219 contrôles de sources ; 251 captures de combat inchangées.

### v0.318 (publiée)

- **v0.318, détail des offres : placement et composition de la défense** (MAJ-176, maquettes de Codex 0e146cdd et 743c0097 acceptées le 5 décembre, branchement demandé le 9 décembre ; fiche `design/Offres_deploiement_v0318.md`) : nouveau `offer_deployment.gd` (déclaré dans les trois listes d'export) avec `facts` (bénéficiaires par `bonus_beneficiaries`, liens de Formation serrée, groupes par type, famille ou défenseur, gain lu par `_extra_bonus_effects`), la miniature à liens `LinkMap` et le dessin des deux aperçus ; `offer_cartouches.gd` passe les cinq offres à `offer_deployment.gd` ; `offer_sheet.gd` : placement seul avec sa miniature puis les lignes des bénéficiaires, composition au-dessus des lignes des défenseurs ; `valley_model.gd` : distances et gains de Formation serrée, Francs-tireurs et Armée variée nommés (`TIGHT_REACH`…), mêmes valeurs. Nouveau test `test_offer_sheet_v318.gd` (32 images) ; `test_offer_sheet_v313.gd` attend les deux aperçus.
- Contrôles v0.318 : régression 202/202 (2 021 385 contrôles Godot, 17 tests Python) ; nouveau test de 27 644 contrôles (32 images) ; 113 défauts introduits exprès, 112 détectés, le dernier sans effet à l'écran ; 68 images sur 68 identiques au pixel près aux maquettes de Codex rejouées sur la v0.317 ; placement égal au combat sur les 181 cartes (1 448 cas), composition égale au combat avec les taux héroïques actuels et anciens (108 cas), dans les deux factions ; règles inchangées (valeurs nommées dans `valley_model.gd`) ; paquet : 1 050 cas sans erreur, 1 218 contrôles de sources ; 251 captures de combat inchangées.

### v0.317 (publiée)

- **v0.317, détail des offres : bonus de dégâts qui grandissent** (MAJ-175, maquettes de Codex c95fe853, 97116a3d et 8a40f08c acceptées le 5 décembre, branchement demandé le 8 décembre ; fiche `design/Offres_progression_v0317.md`) : nouveau `offer_growth.gd` (déclaré dans les trois listes d'export) avec `facts` (gains lus par `_extra_bonus_effects` sur la partie, ou sur un modèle d'essai `trial` pour les vagues restantes, les plafonds et les pas) et le dessin des trois aperçus ; `offer_cartouches.gd` passe les trois offres à `offer_growth.gd` ; `offer_sheet.gd` : Moral seul avec le titre de sa frise, Frénésie et Rage au-dessus des lignes des défenseurs (comme le Pacte) ; `main.gd` : `total_killed` dans la clé de l'aperçu. Aucun fichier du moteur modifié. Nouveau test `test_offer_sheet_v317.gd` (60 images) ; `test_offer_sheet_v313.gd` attend les trois aperçus ; `test_pictures_v292.gd` n'attend plus de lignes par défenseur sous Moral.
- Contrôles v0.317 : régression 201/201 (1 993 598 contrôles Godot, 17 tests Python) ; nouveau test de 1 511 contrôles (60 images) ; 127 défauts introduits exprès, 126 détectés, le dernier sans effet à l'écran ; 64 images sur 64 identiques au pixel près aux maquettes de Codex rejouées sur la v0.316 ; gains égaux au bonus du combat après le choix, après une élimination, à chaque vague préparée et après les réparations, dans les deux factions ; aucun fichier du moteur modifié ; paquet : 1 050 cas sans erreur, 1 217 contrôles de sources ; 251 captures de combat inchangées.

### v0.316 (publiée)

- **v0.316, détail des offres : exemples calculés par le jeu** (MAJ-174, maquettes de Codex b381e1a6, 53a1c48c, be94bd1c et a365a5fd acceptées le 5 décembre, branchement demandé le 8 décembre ; fiche `design/Offres_exemples_calcules_v0316.md`) : nouveau `offer_examples.gd` (déclaré dans les trois listes d'export) avec `facts` (seuils lus par `_victim_bonus` ; tirs, butin et coups joués par `damage_for` et `_apply_damage` sur un modèle d'essai `trial`, même faction et mêmes règles, sans toucher la partie) et le dessin des quatre familles ; `offer_cartouches.gd` passe les six offres à `offer_examples.gd` ; `offer_sheet.gd` : fiche seule avec le titre des exemples. Aucun fichier du moteur modifié. Nouveau test `test_offer_sheet_v316.gd` (24 images) ; `test_offer_sheet_v313.gd` attend les exemples.
- Contrôles v0.316 : régression 200/200 (1 992 481 contrôles Godot, 17 tests Python) ; nouveau test de 849 contrôles (24 images) ; 145 défauts introduits exprès, tous détectés ; 38 images sur 38 identiques au pixel près aux maquettes de Codex rejouées sur la v0.315 ; exemples égaux aux tirs, butins et coups joués dans une vraie partie, dans les deux factions et avec les anciennes règles ; aucun fichier du moteur modifié ; paquet : 1 050 cas sans erreur, 1 216 contrôles de sources ; 251 captures de combat inchangées.

### v0.315 (publiée)

- **v0.315, détail des offres : aperçus sur la miniature** (MAJ-173, maquettes de Codex 22597391, 750bfbf9 et 0aaf160f acceptées le 5 décembre, branchement demandé le 8 décembre ; fiche `design/Offres_apercus_miniature_v0315.md`) : nouveau `offer_maps.gd` (déclaré dans les trois listes d'export) avec `facts`, le dessin des trois aperçus et la miniature à tracé `RouteMap` ; `valley_model.gd` : règles en lecture seule `forge_target` (appelée aussi par `_wave_cleared_bonuses`), `zone_rule` et `ambush_fraction` (constantes `RAMPART_FROM`, `AMBUSH_BEFORE`, `ZONE_BONUS` lues aussi par `_victim_bonus`) ; `campaign_miniature.gd` : point d'accroche `_draw_route_marks` avant le décor ; `offer_cartouches.gd` passe les six offres à `offer_maps.gd` ; `offer_sheet.gd` : fiche seule pour la Forge et les zones, lignes et miniature au-dessus des statistiques pour Promotion et Ascension ; `main.gd` : l'aperçu repart du haut à chaque ouverture. Nouveau test `test_offer_sheet_v315.gd` (96 images, sous la limite de 120 de la régression) ; `test_offer_sheet_v313.gd` attend les nouveaux aperçus. Le repère de combat de la Forge au moment du gain reste à intégrer (fiche de Codex).
- Contrôles v0.315 : régression 199/199 (1 991 558 contrôles Godot, 17 tests Python) ; nouveau test de 19 925 contrôles (96 images, sous la limite de 120 de la régression) ; 154 défauts introduits exprès, tous détectés ; 88 images sur 88 identiques au pixel près aux maquettes de Codex rejouées sur la v0.314 ; texte de l'aperçu inchangé (750 cas) ; combat inchangé (268 parties, dont une variante qui force les zones et la Forge) ; paquet : 1 050 cas sans erreur, 1 215 contrôles de sources ; 251 captures de combat inchangées.

### v0.314 (publiée)

- **v0.314, détail des offres : encarts de forteresse et d'économie** (MAJ-172, maquettes de Codex 200c59f7, 23dff8c7, 2db2a195, d20f15c0 et d2c65029 acceptées le 5 décembre, branchement demandé le 8 décembre ; fiche `design/Offres_encarts_forteresse_v0314.md`) : nouveau `offer_cartouches.gd` (déclaré dans les trois listes d'export) avec `facts` et le dessin des cinq encarts ; `valley_model.gd` : règles en lecture seule `repairs_per_wave`, `interest_gain`, `wave_end_fortress`, `wave_protections`, `last_stand_outcome`, appliquées aussi par `_wave_cleared_bonuses` et la chute ; `offer_sheet.gd` : `build` reçoit les valeurs de l'encart (encart seul avec son titre, ou encart du Pacte au-dessus des lignes) ; `main.gd` passe `OfferCartouches.facts`. Nouveau test `test_offer_sheet_v314.gd` ; `test_offer_sheet_v313.gd` attend les encarts.
- Contrôles v0.314 : régression 198/198 (1 971 557 contrôles Godot, 17 tests Python) ; nouveau test de 5 028 contrôles ; 161 défauts introduits exprès, tous détectés ; 54 images sur 54 identiques au pixel près aux maquettes de Codex rejouées sur la v0.313 ; texte de l'aperçu inchangé (750 cas) ; fin de vague et chute inchangées (23 040 états, 32 chutes) ; combat inchangé (134 parties) ; paquet : 1 050 cas sans erreur, 1 214 contrôles de sources ; 251 captures de combat inchangées.

### v0.313 (publiée)

- **v0.313, détail d'une offre de bonus : pictogrammes, lignes par défenseur, prix, PV et or de combat** (MAJ-171, maquettes de Codex e7e3fd30, d6132c0b, 6abb1d1b, c4c22ce5 et 1d671b4d acceptées le 5 décembre, branchement demandé le 7 décembre ; fiche `design/Offres_fiche_detail_v0313.md`) : nouveau `offer_sheet.gd` (déclaré dans les trois listes d'export) avec `build`, `unit_rows`, `wrapped_label`, `metric`, `price_columns`, `gold_receipt` et `hp_gauges` ; `main.gd` : `_bonus_impact_text` garde l'aperçu et les valeurs par défenseur (`impact_preview`, `impact_units`, `_impact_change`) à côté du texte inchangé, `_set_offer_sheet` pose la fiche et cache le texte, `_update_bonus_panel` place la bande des pictogrammes, le titre propre de la zone et le rappel des achats payés ; anciens portraits devant le texte retirés. Tests : nouveau `test_offer_sheet_v313.gd` ; `test_pictures_v292.gd` lit les portraits dans les lignes. Hors maquette : noms longs (7 sur 50) sur deux lignes, cadre de 47 px.
- Contrôles v0.313 : régression 197/197 (1 966 433 contrôles Godot, 17 tests Python) ; nouveau test de 38 799 contrôles ; 169 défauts introduits exprès, 167 détectés (six après renforcement du test), les 2 autres sans effet observable ; 36 images sur 50 identiques au pixel près aux maquettes de Codex rejouées sur la v0.312, les 14 autres réunissant deux maquettes ; texte de l'aperçu inchangé (750 cas) ; combat inchangé (134 parties) ; paquet : 1 050 cas sans erreur, 1 213 contrôles de sources ; 251 captures de combat inchangées.

### v0.312 (publiée)

- **v0.312, écran de mission : affixe et rappel en cadres, totaux de la mission et repli du maillon** (MAJ-170, maquettes de Codex f55e3c03 et af76d045 acceptées le 4 décembre, ebd7c40f le 5 décembre, branchement demandé le 7 décembre ; fiche `design/Mission_cadres_totaux_maillon_v0312.md`) : nouveau `mission_marks.gd` (déclaré dans les trois listes d'export) avec `affix_key`, `affix_tooltips`, `affix_cards`, `totals` et `mission_totals` ; `main.gd` : `_refresh_affix_cards` et `_refresh_mission_totals`, appelés par `_update_interface` et refaits seulement quand ce qu'ils montrent change ; `valley_view.gd` : `LINK_FALLBACK`, `LINK_FALLBACK_NEAR` et `_link_fallback` (second passage de `open_link_spots`). Tests : nouveau `test_mission_marks_v312.gd` ; `test_heroic_recalls.gd`, `test_pictures_v292.gd`, `test_boss_status.gd` et `test_mission_screen_v296.gd` lisent les cadres et la place de repli. Hors maquette : les cadres s'arrêtent 8 px avant le panneau du boss ; un rappel scellé trop long y garde son sceau sans « Scellé » (missions 141 à 160 en Héroïque).
- Contrôles v0.312 : régression 196/196 (1 928 083 contrôles Godot, 17 tests Python) ; 83 défauts introduits exprès, tous détectés (trois l'ont été après renforcement du test) ; 23 images sur 23 identiques au pixel près à tes maquettes rejouées sur la v0.311 (trois ateliers, deux factions) ; 13 248 maillons relevés, seuls les deux cas de la mission 192 changent ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 212 contrôles de sources sur bureau caché ; 496 captures changées (486 par le seul numéro de version, 6 par les totaux, 4 variations d'animation déjà connues) ; 247/251 références visuelles inchangées, 4 de la mission 171 Héroïque mises à jour après examen (en-tête en cadres).

### v0.311 (publiée)

- **v0.311, prévision de vague : capacités des biomes, chronologie et survol croisé** (MAJ-169, maquettes de Codex 28e99ec5, fa26ce63 et 6c76c7ec acceptées le 5 décembre, branchement demandé le 7 décembre ; fiche `design/Prevision_capacites_chronologie_survol_v0311.md`) : nouveau `forecast_marks.gd` (déclaré dans les trois listes d'export) avec `ability`, `scale_end`, `scale_text`, `span`, `track_color`, `fill_chip` et les nœuds `Ability` et `Track` ; `main.gd` crée un repère et une piste par ligne et le libellé de l'échelle, les place dans `_update_wave_forecast`, puis `_focus_forecast_chips` applique le survol croisé (un même point survolé pour les lignes, les cartouches et les puces). Tests : nouveau `test_forecast_marks_v311.gd` ; `test_readability_v291.gd` écarte le seul couple titre/échelle de son contrôle par lignes entières (lettres séparées, vérifiées lettre par lettre dans le nouveau test).
- Contrôles v0.311 : régression 195/195 (1 916 795 contrôles Godot, 17 tests Python) ; 65 défauts introduits exprès, tous détectés ; 42 prévisions sur 42 identiques au pixel près aux images « après » de Codex (ses trois ateliers rejoués, deux factions) ; 8 000 prévisions de campagne contrôlées ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 211 contrôles de sources sur bureau caché ; 500 captures changées (484 par le seul numéro de version, 15 par la chronologie, 1 variation d'animation) ; 251/251 références visuelles inchangées. Couple titre/échelle écarté du contrôle de lisibilité par lignes (lettres séparées, vérifiées dans le test de la v0.311).

### v0.310 (publiée)

- **v0.310, fiche d'inspection : Golem, Crabe, Bouquetin, Scorpion et Taupe** (MAJ-168, maquettes de Codex 28ae5a90, dc8f7e35, 76a5b2d8, b07ccb1c et 56681708 acceptées le 5 décembre, branchement demandé le 7 décembre ; fiche `design/Capacites_attaquants_inspection_v0310.md`) : `inspection_marks.gd` gagne la famille `attacker` (`attacker_cards`, `ATTACKER_TONES`, vignette de la Braise, seuil de charge `tick` et `Sheet.threshold`) ; `main.gd` transmet la place de la jauge de vie à `Sheet`. Aucun nouveau fichier d'exécution. Tests : nouveau `test_biome_inspection_v310.gd` ; table des familles de `test_inspection_marks_v309.gd` mise à jour.
- Contrôles v0.310 : régression 194/194 (1 530 457 contrôles Godot, 17 tests Python) ; 63 défauts introduits exprès, tous détectés ; 54 fiches sur 54 identiques au pixel près aux images « après » de Codex (ses cinq ateliers rejoués, deux factions) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 210 contrôles de sources sur bureau caché ; 496 captures changées (491 par le seul numéro de version, 5 variations d'animation) ; 251/251 références visuelles inchangées.

### v0.309 (publiée)

- **v0.309, fiche d'inspection : traits, Gardienne, Gueule-de-Vase, relève, bouclier et effets temporaires** (MAJ-167, maquettes de Codex b3ad0fbd, b5f5a18b, 7055ce9e, 3a40a7e1, d100ac1f et 7ae98509 acceptées le 4 décembre, branchées le 7 décembre ; fiche `design/Statuts_fiche_inspection_v0309.md`) : nouveau `inspection_marks.gd` (déclaré dans les trois listes d'export) avec `status` (maquette et cadres de l'ennemi inspecté, priorité bouclier, relève, traits, Gardienne, Gueule-de-Vase), `effects` (effets temporaires et secondes restantes) et `Sheet` (pose, repli, hauteur de la fiche) ; `main.gd` crée `Sheet` dans la fiche et remplace les anciennes lignes de statut dans `_update_enemy_inspector` ; la ligne écrite masquée garde le texte des cadres pour les captures de contrôle. Tests : nouveau `test_inspection_marks_v309.gd` ; `test_guardian_inspection.gd` et `verify_windows_export.py` suivent les nouveaux textes de la Gardienne.
- Contrôles v0.309 : régression 193/193 (1 529 387 contrôles Godot, 17 tests Python) ; 120 défauts introduits exprès, tous détectés ; 52 des 60 zones identiques au pixel près aux images « après » de Codex (les 8 autres : champions au bouclier passés à sa maquette du bouclier) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 210 contrôles de sources sur bureau caché ; 496 captures changées (486 par le seul numéro de version, 7 fiches d'inspection, 3 variations d'animation) ; 251/251 références visuelles inchangées.

### v0.308 (publiée)

- **v0.308, signaux près de la porte : passage bloqué, Dernier souffle et protections restantes** (MAJ-166, maquettes de Codex e06c3792, 24707134, e6bbb2a5 et cdc81dbd acceptées le 5 décembre, branchement demandé le 6 décembre ; fiche `design/Signaux_porte_v0308.md`) : nouveau `gate_cues.gd` (déclaré dans les trois listes d'export) avec `read_events`, `mark_place`, `protection_state`, `GateMark` et `ProtectionRows` ; `main.gd` lit le passage bloqué et le Dernier souffle après chaque mise à jour du combat, les garde pendant les panneaux de choix (`_queue_wave_cues`, `_play_wave_cues`), rafraîchit les cadres dans `_update_interface` et efface le signal à la remise à zéro ; `valley_view.gd` gagne `theft_areas()` (cadres des pastilles de vol, rendu inchangé). Test : `test_gate_cues_v308.gd`.
- Contrôles v0.308 : régression 192/192 (1 525 992 contrôles Godot, 17 tests Python) ; 85 défauts introduits exprès, tous détectés ; 164 zones identiques au pixel près aux images « après » de Codex ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 209 contrôles de sources sur bureau caché ; 496 captures changées (490 par le seul numéro de version, 6 variations d'animation) ; 251/251 références visuelles inchangées.

### v0.307 (publiée)

- **v0.307, signaux de fin de vague : Pacte, réparations, dégâts, intérêts et montées de niveau** (MAJ-165, maquettes de Codex 1884ab7b, 20105d43, 2861dbc1, 9da4013a, 21ce9a4a, d4392fb3 et b990427b acceptées le 5 décembre, branchement demandé le 6 décembre ; fiche `design/Signaux_fin_vague_v0307.md`) : nouveau `wave_cues.gd` (déclaré dans les trois listes d'export) avec `read_events`, `ring_marks`, `draw_level_ring`, `RepairBadge` et `InterestBadge` ; `MaxHealthBadge` reçoit une taille de police (14 px pour le Pacte) ; `main.gd` lit les signaux après chaque mise à jour du combat, sépare la perte des passages du soin, garde les signaux pendant les panneaux de choix (`_queue_wave_cues`, `_play_wave_cues`), relève les défenseurs promus et efface tout à la remise à zéro ; `valley_view.gd` dessine l'anneau dans `_draw_defender_actor` ; `valley_model.gd` gagne `repaired_total` et `pact_cut_total` (lecture seule). Test : `test_wave_end_cues_v307.gd`.
- Contrôles v0.307 : régression 191/191 (1 522 956 contrôles Godot, 17 tests Python) ; 67 défauts introduits exprès, tous détectés ; 562 zones identiques au pixel près aux images « après » de Codex ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 208 contrôles de sources sur bureau caché ; 496 captures changées (490 par le seul numéro de version, 6 variations d'animation) ; 251/251 références visuelles inchangées.

### v0.306 (publiée)

- **v0.306, choix des bonus : carte active, relance, deux choix et maximum de PV** (MAJ-164, maquettes de Codex 76ee96d3, 699b8b91, c482e5ce, f2877db1 et a6f23fc6 acceptées le 5 décembre, branchement demandé le 6 décembre ; fiche `design/Choix_bonus_reperes_v0306.md`) : nouveau `choice_marks.gd` (déclaré dans les trois listes d'export) avec `CardFocus`, `RerollMark`, `ChoiceSteps` et `MaxHealthBadge` ; `main.gd` pose les repères, suit le focus (`gui_focus_changed`, `_refresh_card_focus`), déplace le focus au passage au choix héroïque et garde la variation du maximum jusqu'au dernier panneau (`pending_max_change`) ; `valley_model.gd` gagne `paired_bonus_choice()` (lecture seule). Test : `test_choice_marks_v306.gd`.
- Contrôles v0.306 : régression 190/190 (1 521 335 contrôles Godot, 17 tests Python) ; 49 défauts introduits exprès, tous détectés ; 256 zones identiques au pixel près aux images « après » de Codex ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 207 contrôles de sources sur bureau caché ; 504 captures changées (491 par le seul numéro de version, 8 écrans de choix dans l'en-tête et les coins de la première carte, 5 variations d'animation) ; 251/251 références visuelles inchangées.

### v0.305 (publiée)

- **v0.305, bonus acquis : protections, Dernier souffle et or versé** (MAJ-163, maquettes de Codex e999b439, 408e6724, 6ad58132, a9f28ece et 001bbdc7 acceptées le 5 décembre, branchement demandé le 6 décembre ; fiche `design/Bonus_acquis_etats_v0305.md`) : `bonus_icons.gd` gagne `acquired_state` (lecture seule de la mission), `state_tooltip`, `state_width` et la classe `StateChip` (dessin de Codex) ; `main.gd` pose un repère par carte acquise (`bonus_states`) et un dans la fiche (`bonus_detail_state`), arrête la portée au-dessus du repère et écrit « N or versés ». Tests : `test_bonus_states_v305.gd` ; `test_bonus_icons_v297.gd` attend désormais « 100 or versés » et « 150 or versés » sur les cartes acquises.
- Contrôles v0.305 : régression 189/189 (1 520 357 contrôles Godot, 17 tests Python) ; 40 défauts introduits exprès, 39 détectés (le dernier, l'arrondi du titre, sans effet aujourd'hui) ; 68 zones identiques au pixel près aux images « après » de Codex ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 206 contrôles de sources sur bureau caché ; 496 captures changées (492 par le seul numéro de version, 4 variations d'animation ; aucune ne montre ces bonus) ; 251/251 références visuelles inchangées.

### v0.304 (publiée)

- **v0.304, bilan : résultat de chaque vague et message d'export** (MAJ-162, maquettes de Codex 286261e8 et 5352226a acceptées le 5 décembre, branchement demandé le 6 décembre ; fiche `design/Bilan_resultats_export_v0304.md`) : `summary_marks.gd` gagne `WaveResult` (dessin de Codex) et les constantes du pied ; `main.gd` pose un repère par ligne de l'onglet Vagues (libellé gardé transparent, infobulle et nom accessible), agrandit le panneau de 26 px et place le message court sous le bouton d'export (`_show_report_status`). `report_base` et `report_opener` permettent aux tests d'exporter dans un dossier d'essai et de simuler l'ouverture du dossier. Test : `test_summary_v304.gd`.
- Contrôles v0.304 : régression 188/188 (1 517 805 contrôles Godot, 17 tests Python) ; 36 défauts introduits exprès, tous détectés ; 192 zones identiques au pixel près aux images « après » de Codex ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 206 contrôles de sources sur bureau caché ; 550 captures changées (491 par le seul numéro de version, 54 bilans dans la colonne « Résultat » et le pied, 5 variations d'animation) ; 251/251 références visuelles inchangées.

### v0.303 (publiée)

- **v0.303, PV entiers** (MAJ-161, demande du porteur du 6 décembre : « les calculs ne changent pas, seule la restitution » ; règle du 5 décembre, maquette de Codex 323ee7cb ; fiche `design/PV_entiers_v0303.md`) : `run_report.gd` gagne `whole_hp` (PV restants et maximum, au moins 1 si vivant) et `whole_amount` (PV retirés, 0 si arrondis à zéro), utilisés par `main.gd` (prévision et son infobulle, inspection et panneau du boss à toute difficulté, onglet des défenseurs du bilan, médaillon du boss) et par le rapport lisible (issue du boss, tableau des défenseurs). Données, jauges, calculs et `rapport.json` inchangés. Test : `test_hp_v303.gd` ; `test_mission_panels_v295.gd`, `test_campaign_sample.gd` et `verify_windows_export.py` (inspection des missions 2 et 3) adaptés.
- Contrôles v0.303 : régression 187/187 (1 513 666 contrôles Godot, 17 tests Python), après adaptation de deux suites qui supposaient l'arrondi au-dessus de l'inspection ; 33 défauts introduits exprès, tous détectés ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 206 contrôles de sources sur bureau caché ; 319 captures changées là où des PV s'affichent (179 par le seul numéro de version, 4 variations d'animation) ; 249/251 références visuelles inchangées, 2 références du panneau du boss regardées et renouvelées.

### v0.302 (publiée)

- **v0.302, boutique** (MAJ-160, « Oui, v0.302 », seconde moitié du lot 5 ; fiche `design/Boutique_v0302.md`) : deux maquettes de Codex (d44c12ec, 1980a4b5) et les icônes `po_16` et `possedee_24` du lot 5B. Code : `shop_marks.gd` (nouveau, dans les trois listes d'export avec les deux icônes ; `card_state`, `Mark`, `Benefit`, rendu en liste par `paint`), `shop_screen.gd` (motifs des cartes dans `refresh`, pictogrammes, pastilles et bourse dans `_compare`, flèches de la v0.292 cachées). Test : `test_shop_v302.gd` ; `test_shop_comparison.gd`, `test_heroic_upgrades.gd` et `test_readability_v291.gd` adaptés aux nouveaux libellés.
- Contrôles v0.302 : régression 186/186 (1 509 145 contrôles Godot, 17 tests Python) ; 57 défauts introduits exprès, tous détectés ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 206 contrôles de sources sur bureau caché, après correction d'une attente périmée de `verify_windows_export.py` ; 8 captures changées dans la boutique (493 par le seul numéro de version, 3 variations d'animation) ; 249/251 références visuelles inchangées, 2 références de la boutique regardées et renouvelées ; 17 écrans comparés aux captures de Codex : états identiques hors des bords des images importées, comparatifs aussi, hors des portraits redessinés depuis sa maquette.

### v0.301 (publiée)

- **v0.301, écran des talents** (MAJ-159, « Oui, lot 5 », première moitié du lot 5 ; fiche `design/Talents_v0301.md`) : cinq maquettes de Codex (89b89949, ddb37627, cb24e403, 8f820d37, 1ed8b98f). Code : `talent_marks.gd` (nouveau, dans les trois listes d'export ; `Header`, `TierChip`, `Prerequisite`, `ResetSheet`, rendu en liste par `paint`), `meta_screen.gd` (`TalentButton.plan`, `_dress_header`, `_place_tier_chip`, repère dans `_inspect`, fiche et voile dans `_request_reset`). Test : `test_talents_v301.gd` ; `test_respec_preview.gd` et `test_talent_readability.gd` adaptés. Emblème de la fenêtre en 38 px comme le réglage de Codex (48 px dans ses captures, signalé dans sa boîte).
- Contrôles v0.301 : régression 185/185 (1 501 523 contrôles Godot, 17 tests Python) ; 68 défauts introduits exprès, 67 détectés (le dernier sans effet aujourd'hui) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 201 contrôles de sources sur bureau caché ; 30 captures changées dans l'écran des talents (491 par le seul numéro de version, 5 variations d'animation) ; 249/251 références visuelles inchangées, 2 références des talents regardées et renouvelées ; 30 écrans comparés aux captures de Codex : jauges et repères identiques au pixel, le reste hors des images importées (emblème de la fenêtre en 38 px au lieu de 48).

### v0.300 (publiée)

- **v0.300, menus de campagne, faction, progression et chapitres** (MAJ-158, « Oui, v0.300 », seconde moitié du lot 4 ; fiche `design/Menus_campagne_v0300.md`) : cinq maquettes de Codex (56d60989, 5f668ea7, 76eca11d, ddeaebbc, 4d993c42) et 16 PNG du lot 5B (027a146d) ; pastille « Lourds » de Perce-armures sur l'effet de dégâts dans les offres et les bonus acquis (demande de Codex). Code : `menu_marks.gd` (nouveau, dans les trois listes d'export avec les 16 PNG ; `HomeProgress`, `Tag`, `ChapterMark` et `ChoiceMark` dessinés en liste par `plan` et rendus par `paint`), `main.gd` (`home_progress`, `dress_faction`), `campaign_screen.gd` (`balance_tags`, `_show_rewards`, `chapter_state`, `shop_choice`, `shop_pick`), `bonus_icons.gd` (`condition_rank`). Test : `test_menus_v300.gd` ; `test_home_progress.gd` et `test_bonus_icons_v297.gd` adaptés.
- Contrôles v0.300 : régression 184/184 (1 479 965 contrôles Godot, 17 tests Python) ; 64 défauts introduits exprès, 61 détectés (les trois autres sans effet aujourd'hui) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 200 contrôles de sources sur bureau caché ; 418 captures changées dans les écrans du lot (490 par le seul numéro de version, 6 variations d'animation) ; 243/251 références visuelles inchangées, 8 références des menus de campagne regardées et renouvelées ; 79 zones comparées aux captures de Codex, 37 identiques au pixel (bords d'images importées, portraits recadrés, maquette de faction antérieure à la progression, survol).

### v0.299 (publiée)

- **v0.299, menus de campagne, mission et Héroïque** (MAJ-157, « Oui, lot 4 », première moitié ; fiche `design/Menus_campagne_v0299.md`) : quatre maquettes de Codex (6e517f3b, 836e4f72, d2fee275, 1e83bd84) et ses deux erreurs corrigées (dixième type d'ennemi caché dans les Rencontres, Vents contraires rappelés annoncés décalés). Code : `mission_scout.gd` (liste défilante, fiches à la demande, ligne des chiffres), `campaign_screen.gd` (`recall_rows`, encart : `heroic_news_entries`, `_fill_heroic_news`, `_fill_heroic_reward`, `_layout_heroic_box`), `heroic_overview.gd`, `bonus_icons.gd` (`heroic_layout`, `first_effect`), `heroic_recalls.gd` (`affix_timing`), `main.gd` et `run_report.gd`. Test : `test_menus_v299.gd` ; six tests adaptés (`test_heroic_overview`, `test_heroic_units`, `test_visuals_v274`, `test_heroic_recalls`, `test_pictures_v292`, `test_readability_v291`, ce dernier laisse passer une image toutes les 20 scènes : la file des appels différés de Godot débordait).
- Contrôles v0.299 : régression 183/183 (1 402 645 contrôles Godot, 17 tests Python) ; 51 défauts introduits exprès, 49 détectés (les deux autres sans effet) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 167 contrôles de sources sur bureau caché ; 6 captures changées dans les Rencontres (491 par le seul numéro de version, 5 variations d'animation) ; 251/251 références visuelles inchangées ; 26 zones comparées aux captures de Codex, 5 identiques au pixel (portraits recadrés, PV entiers, bords d'images importées).

### v0.298 (publiée)

- **v0.298, bilan de partie** (MAJ-156, « Oui, lot 3 », fiche `design/Bilan_v0298.md`) : sept maquettes de Codex dans l'Essentiel, les Vagues et les Défenseurs, et `po_24.png` du lot 5B. Code : `summary_marks.gd` (nouveau, dans les trois listes d'export avec `po_24.png`) et `main.gd` (`_build_run_summary`, `_populate_*`, `_fit_summary_tiles`, `_fill_summary_loss_chart`, `_fill_summary_boss`, `_show_route_badges`). Test : `test_summary_marks_v298.gd` ; `test_pictures_v292.gd` adapté (les barres de pertes de l'onglet Vagues sont remplacées).
- Contrôles v0.298 : régression 182/182 (1 015 820 contrôles Godot, 17 tests Python) ; 57 défauts introduits exprès, 55 détectés (police minimale jamais atteinte ; dessin sans rendu) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 167 contrôles de sources sur bureau caché ; 49 captures changées dans le bilan (494 par le seul numéro de version, 2 variations d'animation) ; 251/251 références visuelles inchangées ; 82 zones sur 100 identiques au pixel aux captures de Codex (fusion des arrivées, bords d'images importées).

### v0.297 (publiée)

- **v0.297, pictogrammes des bonus** (MAJ-155, « Oui, lot 2 », fiche `design/Pictogrammes_bonus_v0297.md`) : icônes 5C de Codex dans les offres et les bonus acquis. Code : `bonus_icons.gd` (nouveau, dans les trois listes d'export avec les 52 PNG) et `_update_bonus_panel` (`main.gd`). Test : `test_bonus_icons_v297.gd`, qui compare les associations au manifeste de Codex et retrouve ses tailles de police.
- Contrôles v0.297 : régression 181/181 (1 010 952 contrôles Godot, 17 tests Python) ; 44 défauts introduits exprès, 41 détectés (dessin sans rendu ; deux hauteurs équivalentes sur le catalogue) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 164 contrôles de sources sur bureau caché ; 9 captures changées dans les cartes de bonus (492 par le seul numéro de version, 4 variations d'animation) ; 251/251 références visuelles inchangées ; écrans identiques à la maquette de Codex hors portraits.

### v0.296 (publiée)

- **v0.296, écran de mission, seconde moitié** (MAJ-154, « Oui, enchaîne », fiche `design/Ecran_mission_v0296.md`) : pastilles (`StatChips` dans `portraits.gd`, `main.gd`), touches et maillon (`valley_view.gd`). Le lot 1 est entièrement branché. Test : `test_mission_screen_v296.gd`, qui retrouve les relevés de Codex (touches 169 / 0 / 36, maillon 250 places sur 252).
- Contrôles v0.296 : régression 180/180 (992 048 contrôles Godot, 17 tests Python) ; 60 défauts introduits exprès, 58 détectés (les deux autres sans effet sur les 200 cartes) ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 059 contrôles de sources sur bureau caché ; 115 captures changées sur 1 049, dans la fiche et la spécialisation (plus un fondu d'ennemi) ; 235 références renouvelées (fiche), 251/251 au recontrôle.

### v0.295 (publiée)

- **v0.295, écran de mission** (MAJ-153, « Oui, commence », fiche `design/Ecran_mission_v0295.md`) : première moitié du lot 1 des maquettes de Codex (portraits, icônes 5A, compteurs, PV/menace/butin, prix et places). Images reprises de `origin/art/codex` (112 fichiers), code dans `portraits.gd` et `main.gd`. Test : `test_mission_panels_v295.gd`.
- Contrôles v0.295 : régression 179/179 (944 594 contrôles Godot, 17 tests Python) ; 43 défauts introduits exprès, tous détectés ; combat inchangé (134 parties, même empreinte) ; paquet 1 050 cas et 1 059 contrôles de sources sur bureau caché ; 978 captures changées sur 1 049, toutes aux places prévues ; références visuelles renouvelées, 251/251 identiques.

### v0.294 (publiée)

- **v0.294, prévision allégée** (MAJ-152, « Oui, allège-la », fiche `design/Prevision_un_groupe_v0294.md`) : une condition dans `_update_wave_forecast` (`main.gd`). Test : `test_forecast_single_group_v294.gd` (18 défauts introduits exprès, tous détectés).
- **Outillage** : `run_regression.py` attend 1 500 s par suite par défaut (30 s avant, 27 suites dépassaient) ; la commande de `AGENTS.md` sans `--timeout` passe.
- Contrôles v0.294 : régression 178/178 (865 761 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 835 contrôles de sources sur bureau caché ; 240 captures changées, toutes dans la prévision ; 251/251 références identiques.

### v0.293 (publiée)

- **v0.293, neuf repères de plateau de Codex** (MAJ-151, « Oui, branche-les », fiche `design/Reperes_plateau_v0293.md`) : tout est dans `valley_view.gd`. Test : `test_board_markers_v293.gd` (55 défauts introduits exprès, tous détectés).
- Contrôles v0.293 : régression 177/177 (723 151 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 835 contrôles de sources sur bureau caché ; panneaux identiques sur 1 049 captures ; combat identique sur 134 parties rejouées ; 239 références renouvelées, 251/251 au recontrôle.

### v0.292 (publiée)

- **v0.292, lot 4 de la revue de lisibilité** (MAJ-149, « Oui, lot 4 », fiche `design/Images_interface_v0292.md`) : `portraits.gd`, portraits et pictogrammes existants dans tous les écrans, `bonus_beneficiaries` dans `valley_model.gd` (lecture seule). Test : `test_pictures_v292.gd` (45 défauts introduits exprès, tous détectés).
- **Défaut de la v0.291 corrigé** : fiches des chapitres 13 et 17 (chaînes GDScript sur plusieurs lignes + fins de ligne CRLF). Écrire les sauts de ligne avec « \n » : le test l'impose.
- **Lot 5 demandé à Codex** (MAJ-150, « Oui, lot 5 ») : `design/Format_icones_interface.md`, `design/icones_interface.json`, contrôle `prototype/tools/check_icons.py`. Rien n'est branché ; brancher chaque sous-lot (5A, 5B, 5C) après validation du porteur, en retirant le texte remplacé. Au branchement, afficher aussi les pictogrammes d'affixe à leur taille native de 24 px (20 et 28 px en v0.292).
- Contrôles v0.292 : régression 176/176 (678 801 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 835 contrôles de sources sur bureau caché ; combat identique sur 134 parties rejouées ; 144 références renouvelées (panneaux), 251/251 au recontrôle.

### v0.291 (publiée)

- **v0.291, lots 1 à 3 de la revue de lisibilité** (MAJ-148, « Lots 1, 2 et 3 », fiche `design/Lisibilite_v0291.md`) : pertes exactes (`damage_taken`), textes de développement et doublons retirés, numéros E1 à E6 montrés seulement après une touche 1 à 6. Test : `test_readability_v291.gd` (une trentaine de défauts introduits exprès, tous détectés).
- Contrôles v0.291 : régression 175/175 (633 536 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; combat identique sur 134 parties rejouées ; 249 références renouvelées (panneaux), 251/251 au recontrôle.

### v0.290 (publiée)

- **v0.290, maillon des cases compatibles** (MAJ-147, « Oui, intègre-le », fiche `design/Maillon_synergies_v0290.md`) : `missing_proximity` dans `valley_view.gd`, ligne courte et infobulles dans `main.gd`. Test : `test_synergy_slots_v290.gd`. Limite : maillon caché par le défenseur sélectionné dans 2 % des cas.
- Contrôles v0.290 : régression 174/174 (384 526 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; `valley_model.gd` inchangé ; captures 251/251 sans écart.

### v0.289 (publiée)

- **v0.289, médaillon des Éruptions** (MAJ-146, « Oui, intègre-le », fiche `design/Medaillon_Eruptions_v0289.md`) : `_draw_eruption_badge` dans `valley_view.gd`, bandeau sans numéro. Test : `test_eruption_badge_v289.gd`. Respiration des défenseurs figée dans les captures.
- Contrôles v0.289 : régression 173/173 (376 622 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; `valley_model.gd` inchangé ; 18 références renouvelées, 251/251 au recontrôle ; la capture du Paladin ne varie plus.

### v0.288 (publiée)

- **v0.288, libellés au-dessus des unités** (MAJ-144, « Oui, passe-les », fiche `design/Libelles_plateau_v0288.md`) : `_draw_board_captions` dans `valley_view.gd`. Rendu seulement. Test : `test_board_depth_v287.gd` (complété).
- **Règle de lisibilité** confirmée par le porteur et reprise dans `AGENTS.md` (MAJ-145, GDD 1.29). La revue des écrans existants reste à faire.
- Contrôles v0.288 : régression 172/172 (342 506 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; `valley_model.gd` inchangé ; 21 références renouvelées, 249/251 au recontrôle (les deux captures du Paladin de la mission 171 varient avec l'horloge réelle ; une passe réussie sur trois). **À faire, technique** : figer la respiration des défenseurs dans les captures (`frozen_ambient`, `_draw_sheet_defender`), puis renouveler les références.

### v0.287 (publiée)

- **v0.287, profondeur du plateau** (MAJ-143, « Oui, corrige tout », fiche `design/Profondeur_plateau_v0287.md`) : une seule file de volumes (`_stage`, `_at`, `stage_before`) et des marques à plat (`_mark`) dans `valley_view.gd`. Rendu seulement. Test : `test_board_depth_v287.gd`.
- **À décider par le porteur** : textes qui nomment encore E1 à E6 (bandeau des Éruptions, synergies à former, bilan) ; pastille de niveau déplacée sur 40 missions.
- Contrôles v0.287 : régression 172/172 (342 503 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; `valley_model.gd` inchangé ; 20 576 images sur 20 688 identiques à la copie triée de l'audit, les autres expliquées ; références visuelles changées renouvelées (63) puis 251/251 au recontrôle.

### v0.286 (publiée)

- **v0.286, plateau sans étiquettes E1 à E6** (MAJ-141, « Oui, retire-les », fiche `design/Plateau_sans_etiquettes_v0286.md`) : `_draw_slot_selection` dans `valley_view.gd`. Test : `test_board_labels_v286.gd`.
- **Audit de profondeur** du porteur fait sur cette version (`design/Audit_profondeur_v0286.md`), corrigé en v0.287.
- Contrôles v0.286 : régression 171/171 (325 377 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; 104 parties égales à la v0.285 ; 239 références visuelles renouvelées (étiquettes retirées) puis 251/251 au recontrôle.

### v0.285 (publiée)

- **v0.285, ralentissement affiché à l'impact** (MAJ-140, « Oui, aligne-les », fiche `design/Ralentissement_impact_v0285.md`) : `slow_display_pending` dans `valley_view.gd`. Rendu seulement. Test : `test_slow_display_v285.gd`.
- Contrôles v0.285 : régression 170/170 (316 735 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; 104 parties égales à la v0.284 ; deux références visuelles renouvelées (Chaman des marais), 249/251 conformes.

### v0.284 (publiée)

- **v0.284, badge de l'Alchimiste à l'impact** (MAJ-139, « Oui, aligne-le », fiche `design/Badge_Alchimiste_v0284.md`) : `VOLATILE_DISPLAY_TYPES` dans `valley_view.gd`. Rendu seulement.
- Contrôles v0.284 : régression 169/169 (316 621 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; 104 parties égales à la v0.283 ; captures 251/251 (la série `hero_alliance_coast171play` dépasse parfois le seuil quand le PC est chargé : respiration du Paladin au temps réel, la rejouer seule).

### v0.283 (publiée)

- **v0.283, badge du Marchand à l'impact** (MAJ-138, « Oui, aligne-le », fiche `design/Badge_Marchand_v0283.md`) : `LOOT_DISPLAY_TYPES` dans `valley_view.gd`. Rendu seulement.
- Contrôles v0.283 : régression 169/169 (316 617 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; 104 parties égales à la v0.282 ; deux références visuelles renouvelées (Marchand), 249/251 conformes.

### v0.282 (publiée)

- **v0.282, lots de Codex du 29 novembre et de la nuit** (MAJ-137, « Oui, intègre-les », fiche `design/Integration_visuels_v0282.md`). `valley_model.gd` : informations d'affichage sur l'événement `updraft`, sans effet. Test : `test_visuals_v282.gd`.
- **À décider par le porteur** : six missions de la Horde en Héroïque au plancher (101, 131, 132, 141, 183, 189) et mission 85 de l'Alliance.
- Contrôles v0.282 : régression 169/169 (316 614 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 834 contrôles de sources sur bureau caché ; 140 parties égales à la v0.281 ; 69 références visuelles renouvelées puis 251/251 au recontrôle.

### v0.281 (publiée)

- **v0.281, miniatures de campagne** (MAJ-136, « Oui, intègre-les », fiche `design/Integration_miniatures_v0281.md`) : nouveau script `campaign_miniature.gd`, aucune image nouvelle, aucune règle. Test : `test_campaign_miniature_v281.gd`.
- Contrôles v0.281 : régression 168/168 (316 208 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 827 contrôles de sources sur bureau caché ; comparaison visuelle 151/159 identiques, 8 références renouvelées (miniature de l'écran de campagne).

### v0.280 (publiée)

- **v0.280, repères et panneaux de combat** (MAJ-135, « Oui, intègre-les », fiche `design/Integration_visuels_v0280.md`) : `valley_view.gd`, `main.gd` et `assets/ui/combat/`. Aucune règle. Test : `test_combat_marks_v280.gd`. Presque toutes les références visuelles de combat sont renouvelées (numéros d'emplacement et bouton de vitesse visibles partout).
- Contrôles v0.280 : régression 167/167 (301 371 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 826 contrôles de sources sur bureau caché ; 239 références visuelles renouvelées puis 251/251 identiques au recontrôle.

### v0.279 (publiée)

- **v0.279, effet de zone de l'unité de base dans le comparatif** (MAJ-134, « Oui, montre-le », fiche `design/Comparatif_effet_zone_v0279.md`) : `shop_screen.gd` seulement (`_area_cells`, huit lignes au plus). Aucune règle ni valeur. Test : `test_shop_area_v279.gd`.
- Contrôles v0.279 : régression 166/166 (278 051 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 774 contrôles de sources sur bureau caché ; comparaison visuelle 159/159 identiques.

### v0.278 (publiée)

- **v0.278, brûlure affichée dans la boutique** (MAJ-133, « Oui, affiche-la », fiche `design/Brulure_boutique_v0278.md`) : `shop_screen.gd` seulement (carte, comparatif, numéro de page). Aucune règle ni valeur. Test : `test_shop_burn_v278.gd`.
- Contrôles v0.278 : régression 165/165 (276 869 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 774 contrôles de sources sur bureau caché ; comparaison visuelle 161/163 identiques, 2 références renouvelées (numéro de page).

### v0.277 (publiée)

- **v0.277, seconde passe de la boutique** (MAJ-132, « Oui, seconde passe », fiche `design/Reequilibrage_boutique_v0277.md`) : Sentinelle elfe 11 → 10 ; Mage de la foudre humain 16 / 8,7 → 17 / 9,2 ; Éclaireur-observateur 7,8 → 6,2 ; Marchand mercenaire 11,5 → 11. `rules_v277` et `Shop.VALUES_V276` ; `stats_for(…, before)` : 276 pour les dégâts d'avant la v0.276, 277 pour ceux de la v0.276, 0 pour ceux du jour ; `faction_study.gd` : `V276=1`. Test : `test_shop_values_v277.gd`. Réglage et contrôle : `design/essais/equilibre_bonus/v277/`.
- **Reste signalé, sans être touché** : à six défenseurs, le Brûleur (−24,9), le Vétéran royal (−22,5, une mission), le Mage de givre (−20,8), le Marchand (−17,1, deux missions), le Mage de la foudre (−14,9, trois missions), le Prêtre guerrier (−15,2, deux missions) et le Pyromancien (−13,5, trois missions) sont au-dessous de la cible ; avis du porteur en jeu attendu.
- Contrôles v0.277 : régression 164/164 (275 956 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 774 contrôles de sources sur bureau caché ; 104 parties égales à la v0.276 ; comparaison visuelle 154/163 identiques, 9 références renouvelées (dégâts affichés).

### v0.276 (publiée)

- **v0.276, boutique rééquilibrée** (MAJ-131, O-031 tranchée : « Option 2 », fiche `design/Reequilibrage_boutique_v0276.md`) : Pyromancien 9/8, treize unités relevées par leurs dégâts. `rules_v276` et `Shop.VALUES_V275` pour les anciens rapports ; `faction_study.gd` : `V275=1`. Test : `test_shop_values_v276.gd`. Calibrage et contrôle : `design/essais/equilibre_bonus/v276/`.
- **Ne pas repasser `tune_shop.py`** sans regarder : il réécrirait le rayon d'aura 4,2 du modèle avec le 3,6 des cartes.
- Contrôles v0.276 : régression 163/163 (275 090 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 774 contrôles de sources sur bureau caché ; 94 parties égales à la v0.275 ; comparaison visuelle 154/183 identiques, 29 références renouvelées (dégâts affichés).

### v0.275 (publiée)

- **Boutique mesurée (30 novembre, « Oui, mesure », O-031)** : fiche `design/Mesure_boutique_v0275.md`, données `design/essais/equilibre_bonus/v276/`. Trop forte : Pyromancien (+33 ; cause : brûlure 22 réglée en v0.198 quand le modèle ne l'appliquait pas). Trop faibles : sept unités de l'Alliance, quatre de la Horde. **Option 2 décidée et appliquée en v0.276.**
- **Codex** : nouveaux lots notés validés le 30 novembre (pictogrammes du bandeau d'affixes, Courants ascendants, frappe du Seigneur retouchée, emblèmes des onglets), à intégrer à la demande du porteur.
- **v0.275, bonus des Vétérans** (MAJ-130, O-030 tranchée, fiche `design/Bonus_Veterans_v0275.md`) : `prepare_next_wave()` ne vide plus `bought_waves` ; `rules_v275` pour les anciens rapports ; `test_veterans_v275.gd` enchaîne vraiment les vagues. `faction_study.gd` : `V274=1` (ancien comportement) et `AUXTYPES=40,45` (types de boutique à jouer).
- Contrôles v0.275 : régression 162/162 (273 628 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 774 contrôles de sources sur bureau caché ; 28 parties sans Vétéran égales à la v0.274.

### v0.274 (publiée)

- **v0.274, neuf lots de Codex validés** (MAJ-129, fiche `design/Integration_visuels_v0274.md`) : fichiers repris un par un depuis `art/codex`. Rendu et interface seulement ; le modèle ne gagne qu'une copie de marche dans l'événement d'élimination du Seigneur (`walk`). Tests : `test_visuals_v274.gd`.
- **Non intégrés** : élimination du Crabe et Courants ascendants (avis du porteur).
- **À décider par le porteur (O-030)** : le bonus des deux Vétérans (+16 % par vague survivée) vaut toujours 0 en partie réelle, `prepare_next_wave()` vide `bought_waves`. Non corrigé : cela renforce deux unités et demande un jeu de règles pour les anciens rapports. Si on corrige, vérifier que le cri du Seigneur ne se joue toujours qu'une fois (il compare la vague d'achat à la vague courante : c'est déjà le cas).
- **Toujours à décider** : six missions de la Horde en Héroïque au plancher (101, 131, 132, 141, 183, 189) et mission 85 de l'Alliance.
- Contrôles v0.274 : régression 161/161 (273 159 contrôles Godot, 17 tests Python, `--timeout 1500`) ; paquet 1 050 cas et 774 contrôles de sources sur bureau caché ; 28 parties égales à la v0.273 ; 11 références visuelles renouvelées après regard.

### v0.273 (publiée)

- **v0.273, Héroïque de la Horde recalé** (MAJ-128, fiche `design/Recalage_Horde_Heroique_v0273.md`) : 35 coefficients baissés, aucun relevé ; Normal et Alliance inchangés. Règles de réglage écrites avant les mesures, contrôle sur graines neuves (31 à 60). Un écart noté : mission 111 à 113 au lieu de 108.
- **Panneau du boss** : commence à x 460 (460 px de large) ; la ligne d'affixe n'est plus recouverte. Contrôle de largeur dans `test_boss_status.gd`.
- **Décisions attendues du porteur** : six missions de la Horde trop dures déjà au plancher (101, 131, 132, 141, 183, 189) ; mission 85 de l'Alliance en Héroïque (29 %, 9 tirages sur 30 sans gagnant).
- Contrôles v0.273 : régression 160/160 (267 911 contrôles Godot, 17 tests Python ; `test_slate_campaign.gd` dure de 4 à 7 minutes, ne pas passer `--timeout 120`) ; paquet 1 050 cas et 752 contrôles de sources sur bureau caché ; 28 références visuelles (boss) renouvelées après regard.

### v0.272 (publiée)

- **v0.272, visuels validés de Codex** (MAJ-127, fiche `design/Integration_visuels_v0272.md`) : fichiers repris un par un depuis `art/codex`, rendu dans `valley_view.gd`, repère `birth` des Braises dans le modèle (rendu seulement), grille de planches `columns`. Combat identique à la v0.271 (112 études égales ligne à ligne).
- **Non intégrés** : élimination du Crabe, laurier, Courants ascendants (avis du porteur) ; frappe et cri du Seigneur de guerre (à finaliser par Codex).
- Contrôles v0.272 : régression 160/160 (267 791 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 752 contrôles de sources sur bureau caché ; 267 captures égales à celles de la v0.271.
- Après publication (29 novembre, tests et documents seulement, jeu inchangé) : références de `visual_regression.py` renouvelées (251 captures, nouveau groupe `attackers`, graine fixe `--capture-seed=3`, tolérance de la mission 71 retirée : `design/Regression_visuelle.md`). Lecture ×2 et ×3 et unités héroïques regardées dans le jeu exporté.
- **État des cibles mesuré sur 30 graines** (40 missions, rien de recalé) : Normal et Héroïque dans la cible en moyenne ; Horde en Héroïque trop dure aux chapitres 9 et 11 à 13 (`design/Etat_cibles_v0272.md`). Décision du porteur : « Horde Héroïque seule » (v0.273).

### v0.271 (publiée)

- **v0.271, versions Horde de 14 bonus** (MAJ-126, fiche `design/Bonus_Horde_v0271.md`) : `rules_v271`, textes, rejeu ; PV et notes de référence inchangés, décision du porteur du 29 novembre (« Oui, publie », sans relever les PV).
- **Méthode de mesure** : l'observation est la graine (une graine donne presque les mêmes offres partout). Mesurer sur 30 graines et une vingtaine de missions, par paires de graines, avec un intervalle (`v271/mesure_graines.py`). Les calibrages des v0.255 à v0.266 et la cible MAJ-79 reposent sur trois à six graines : à refaire si le porteur le décide. Les notes en ligne de la v0.270 gardent leurs chiffres : ne pas les modifier sans son accord.
- Contrôles v0.271 : régression 159/159 (267 645 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 706 contrôles de sources sur bureau caché ; captures des cartes inspectées.
- **Prochain lot** : visuels de Codex notés validés dans sa boîte aux lettres (Golem, Braise, Scorpion, Taupe, Crabe, Paladin, champions).

### v0.270 (publiée)

- **v0.270, Golem et Braise** (MAJ-125, fiche `design/Integration_Golem_Braise_v0270.md`) : lots Codex `419f6446` et `31c1d9cf` repris sur `main` (cherry-pick) ; `enemy_art.gd` (textures, cadres, teintes retirées), trois listes d'export, `test_biome_attackers.gd`. La marche du Golem (`1017fedb`) attend l'avis du porteur : non intégrée.
- **v0.270, mesure de l'Héroïque pour un joueur ordinaire** (fiche `design/Heroique_joueur_ordinaire_v0270.md`, scripts `design/essais/equilibre_bonus/v270/`) : aucune règle ne change. Horde ordinaire 27 % de marge contre 58 % en joueur avisé, 186 parties sur 600 perdues par les 30 compositions. **Question ouverte au porteur** : garder la cible avisée, recalibrer pour le joueur ordinaire, ou revoir les 16 bonus faibles de la Horde.
- Contrôles v0.270 : régression 158/158 (267 482 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 706 contrôles de sources sur bureau caché ; captures du Golem et des Braises inspectées (sources et jeu exporté, missions 71 et 74, deux factions).

### v0.269 (publiée)

- **v0.269, laurier et unité héroïque** (MAJ-124, fiche `design/Recompenses_heroiques_v0269.md`, décisions du porteur du 28 novembre 2026) : `shop_catalogue.gd` (`HEROIC_UNITS`, `heroic_unit_for`, `is_heroic_unit`), `valley_model.gd` (types 48 et 49, `configure_heroic_unit`, `guardian_rate`, limite d'un exemplaire, niveau 3), `meta_profile.gd` (`heroic_unit_unlocked`), `main.gd` (cinq boutons d'achat, `--capture-heroic-unit`), rapport et rejeu (`heroic_unit`, v0.269 et plus), `shop_art.gd` et `animation_library.gd` (visuels provisoires), `campaign_screen.gd` (`LaurelBadge`, lauriers, compte). Rayon d'aura mis à 4,2 cases (3,6 annoncé par erreur), **confirmé par le porteur le 28 novembre 2026**. Dessins demandés à Codex (`TODO_VISUELS.md`, boîte aux lettres). Test `test_heroic_units.gd`.
- Contrôles v0.269 : régression 158/158 (267 482 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 702 contrôles de sources sur bureau caché ; captures des lauriers et des unités héroïques inspectées (sources et jeu exporté).

### v0.268 (publiée)

- **v0.268, amélioration héroïque des unités de boutique** (MAJ-123, fiche `design/Amelioration_heroique_v0268.md`, décisions du porteur du 28 novembre 2026) : `meta_profile.gd` (clé facultative `shop_heroic`, `heroic_upgraded`, `heroic_upgraded_types`, `heroic_upgrade_error`, `buy_heroic_upgrade`, `valid_heroic_upgrades`), `valley_model.gd` (`HEROIC_UPGRADE_BONUS` 0,30, `configure_heroic_upgrades`, `heroic_upgrade_bonus` dans les bonus communs), `main.gd` (transmission au lancement héroïque, capture `--capture-shop-heroic`), `run_report.gd` et `report_replay.gd` (`heroic_upgrades`, v0.268 et plus), `shop_screen.gd` (bouton d'amélioration), `campaign_screen.gd` (mention sur la ligne de l'option), test `test_heroic_upgrades.gd`. **Questions ouvertes pour le porteur** : distinction de fin de chapitre héroïque, récompense de fin d'Héroïque (nouvelle unité, titre ou plus tard), amélioration mythique.
- Contrôles v0.268 : régression 157/157 (266 916 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 702 contrôles de sources sur bureau caché ; captures de la boutique (sources et jeu exporté) inspectées.

### v0.267 (publiée)

- **v0.267, encart et fiche de l'Héroïque** (MAJ-122, fiche `design/Ecran_Heroique_v0267.md`, choix du porteur du 28 novembre 2026) : `scripts/heroic_overview.gd` (nouveau, trois listes d'export ; `new_traits`, `new_bonuses`, `chapter_news`, `trait_icon`, `listing`), encart dans `campaign_screen.gd` (`heroic_box`, `_refresh_heroic_box`, `_heroic_detail`, fiche bloquante comme l'aperçu), option `--capture-heroic-overview` (`main.gd`), test `test_heroic_overview.gd`.
- Contrôles v0.267 : régression 156/156 (266 868 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 702 contrôles de sources sur bureau caché ; captures de l'encart et de la fiche (chapitres 3, 11 et 20) inspectées, sources et jeu exporté.

### v0.266 (publiée)

- **v0.266, chapitres 1 à 10 de l'Héroïque fiabilisés** (MAJ-121, fiche `design/Calibrage_Heroique_ch1_10_v0266.md`, demande du porteur du 28 novembre 2026) : missions 1 à 100 de `HEROIC_HP_COEFFICIENTS` affinées sur la moyenne des tirages 4 à 9 (`design/essais/equilibre_bonus/v266/affinage_ch1_10.py`), contrôle sur 1 à 3 ; 26 réglages modifiés ; 184 réglages sur 200 dans la cible en moyenne sur neuf tirages, marge moyenne 52 % (Alliance) et 56 % (Horde) ; `test_heroic_calibration.gd` : aucun coefficient calibré sous le plancher.
- Contrôles v0.266 : régression 155/155 (266 839 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 701 contrôles de sources sur bureau caché ; capture de l'onglet Héroïque du jeu exporté inspectée. Contrôle sur les tirages 1 à 3 : Alliance 44 % (plus bas que sur les six tirages de l'affinage), Horde 57 % ; sur neuf tirages, 52 et 56 %.

### v0.265 (publiée)

- **v0.265, visuels validés intégrés** (MAJ-120, fiche `design/Integration_visuels_v0265.md`) : lots de Codex repris un par un sur `main` (fusion jusqu'à `100f39b0`, puis reprise de `d7a5ed24`, `d99f4499`, `f3c95498`, `99f8ef48`, `6b9c4c9b`, `dfcf09fd`, `3fd547c7`, `4de1eed8`, `9ce24ce7`, `4fab96a7`) ; **non repris, en attente du porteur : Courants ascendants `e7a44e57`, poses du Golem et de la Braise `419f6446`**. Code : `valley_view.gd` (`ALARM_EFFECT_ID`, `alarm_sheets_ready`, `alarm_crowd_factor`, `_draw_alarm_*`, bandeau identifié par `id`, `CHAMPION_TRAITS_TEXTURE`, `CHAMPION_AURA_TEXTURE`, `ibex_charge_effort`, `ibex_charge_degree`, Bouquetin dans `ROUTE_TILTED_WALKERS`, `IBEX_DUST_ID` dans `_draw_eliminations`), `valley_model.gd` (`enemy_id` sur l'éclat du cor, `_break_shield` et événement `shield_break`, bonus de charge gardé dans l'événement d'élimination du Bouquetin), `enemy_art.gd` (silhouette du Bouquetin sans teinte). Planches de marche et de charge copiées de `design/essais/` vers `assets/animations/enemy.neutral.ibex*` et `effect.ibex_elimination`. Fichiers `.import` générés (`--import`).
- Contrôles v0.265 : régression 155/155 (266 639 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 701 contrôles de sources sur bureau caché ; captures en combat du cor, des champions et du Bouquetin inspectées (sources et jeu exporté) ; élimination du Bouquetin non saisie en capture, couverte par les tests. En attente du porteur sur `art/codex` : Courants ascendants `e7a44e57`, Golem et Braise `419f6446`.

### v0.264 (publiée)

- **v0.264, renfort des bonus de l'Héroïque** (MAJ-119, fiche `design/Renfort_Heroique_v0264.md`, décisions du porteur du 28 novembre 2026) : `Campaign.heroic_offer_waves(chapitre, rules_v264)` (vagues 2, 4 et 8 à partir du chapitre 11), `ValleyModel.rules_v264`, `heroic_waves()`, `heroic_offer_waves` (vagues imposées pour les études, `HEROIC_WAVES` dans `tools/faction_study.gd`) ; rejeu : `rules_v264_for` ; `main.gd` : `BONUS_SLOTS` 8, deux rangées de quatre au-delà de six bonus, noms en 17 px dans les cartes étroites, `_fill_summary_bonuses` (bilan sur deux colonnes). Catalogue : missions 101 à 200 recalibrées (`design/essais/equilibre_bonus/v264/` : calibrage sur les tirages 7 à 9, premier contrôle 4 à 6 qui montrait la Horde trop dure, affinage sur la moyenne des tirages 4 à 9, contrôle final 1 à 3) ; coefficients moyens 111 et 115 % ; en moyenne sur neuf tirages, 169 réglages sur 200 dans la cible, marge moyenne 54 % (Alliance) et 55 % (Horde) au lieu de 35 et 32 % en v0.263, aucune mission perdue sur les neuf tirages. Variantes de renfort mesurées : `design/essais/equilibre_bonus/v263/renfort_bonus.py`.
- Contrôles v0.264 : régression 155/155 (266 605 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 672 contrôles de sources sur bureau caché ; captures du choix héroïque de la vague 2, des sept cartes et des PV héroïques (mission 162) inspectées depuis le jeu exporté.
- **Prochaine étape (demandes du porteur du 28 novembre 2026)** : intégrer le Cor d'alarme (`1ceb2750`, validé, consigné dans `100f39b0`) et les pictogrammes et l'aura des champions (`d7a5ed24`, validés, consignés dans `d99f4499`). Sur `art/codex`, ces commits encadrent les Courants ascendants (`e7a44e57`), qui attendent l'avis du porteur : fusionner jusqu'à `100f39b0` puis reprendre seulement `d7a5ed24` et `d99f4499`. Statut du bouquetin `f3c95498` à vérifier.

### v0.263 (publiée)

- **v0.263, plancher des PV de l'Héroïque** (MAJ-118, fiche `design/Plancher_Heroique_v0263.md`, décisions du porteur du 28 novembre 2026) : l'Héroïque a toujours plus de PV que le Normal et le Mythique en aura plus que l'Héroïque ; plancher + 5 % (`HEROIC_MIN_COEFFICIENT` 105, `heroic_hp_coefficient` = max(calibré, plancher)) ; 149 réglages relevés. Mesure (`design/essais/equilibre_bonus/v262/planchers_heroique.py`, tirages 4, 5 et 6) : chapitres 11 à 20 à 35 % (Alliance) et 32 % (Horde) de marge, 8 missions perdues par toutes les compositions. **Prochaine étape demandée par le porteur : proposer un renfort des bonus** pour revenir dans la cible aux chapitres 11 à 20. Le Mythique (lot 6) devra avoir plus de PV que l'Héroïque, mission par mission.
- Contrôles v0.263 : régression 155/155 (266 306 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 672 contrôles de sources sur bureau caché ; captures de l'onglet Héroïque du jeu exporté inspectées (mission 101 à 256 et 260 %).

### v0.262 (publiée)

- **v0.262, calibrage de l'Héroïque** (lot 5 du cadrage, MAJ-117, fiche `design/Calibrage_Heroique_v0262.md`, cible validée par le porteur le 27 novembre 2026 : joueur avisé, 40 à 70 % de marge) : `campaign_catalogue.gd` : `HEROIC_HP_COEFFICIENTS` (2 × 200 coefficients en % des PV du Normal de la faction), `heroic_hp_coefficient()`, `faction_hp_percent(…, HEROIC)` borné de 100 à 800 ; `HEROIC_HP_PERCENT` (130) gardé pour mémoire. Rapports des v0.257 à v0.261 inchangés au rejeu (PV joués enregistrés). `tools/faction_study.gd` : `HEROIC_COEF`. Tests : `test_heroic_calibration.gd` (nouveau), `test_difficulties.gd` adapté.
- Calibrage (`design/essais/equilibre_bonus/v262/`, `calibrage_heroique.py`, état repris au relancement) : encadrement sur le tirage 7 puis moyenne des tirages 7, 8 et 9, environ 4 650 études. 386 réglages sur 400 dans la cible (marge moyenne 56 % Alliance, 58 % Horde) ; quatorze falaises hors cible (32 à 80 %) ; **95 réglages sous les PV du Normal** (44 Alliance, 51 Horde), tous aux chapitres 11 à 20, sans plancher : le porteur peut en demander un. Contrôle sur les tirages 4, 5 et 6 (`controle_heroique.py`) : 294 sur 400 dans la cible, marge moyenne 49 % et 51 %, 377 entre 30 et 80 %, aucune mission perdue sur les trois tirages ; biais d'environ 7 points sous les tirages du calibrage.
- Contrôles v0.262 : régression 155/155 (265 505 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 672 contrôles de sources sur bureau caché ; captures de l'onglet Héroïque du jeu exporté inspectées (PV calibrés affichés pour les missions 25 et 101).

### v0.261 (publiée)

- **v0.261, bonus héroïques renforcés** (MAJ-116, fiche `design/Bonus_heroiques_v0261.md`, validés par le porteur le 27 novembre 2026) : `ValleyModel.rules_v261`, `HEROIC_VALUES` / `HEROIC_VALUES_V260` lues par `hv()`, second choix héroïque (`heroic_choice`, ouvert par `choose_bonus` aux vagues 4 et 8, offre journalisée `"heroic": true`, `_draw_heroic_offer`, relance), `max_bonuses()` ; rejeu : `rules_v261_for`, `BONUS_TEXTS_V260` ; `main.gd` : six emplacements de cartes, deux rangées au-delà de quatre bonus, titre « Choisissez un bonus héroïque », compteur sur `max_bonuses()` ; `tools/faction_study.gd` : boucle sur le second choix. `test_heroic_bonuses.gd` réécrit.
- Mesure : en joueur avisé, marge moyenne de l'Héroïque 31 % (Alliance) et 41 % (Horde), contre 23 et 35 % en v0.260 ; missions perdues par toutes les compositions : 20 et 12 sur 40 (25 et 21) ; gain surtout aux chapitres 4 à 10 ; chapitres 11 à 20 toujours perdus (PV × 1,3) : le lot 5 reste à faire. Notes des bonus remesurées (`design/essais/equilibre_bonus/v261/`).
- Contrôles v0.261 : régression 154/154 (264 299 contrôles Godot, 17 tests Python) ; paquet 1 050 cas et 672 contrôles de sources sur bureau caché ; captures du second choix et des six bonus inspectées (sources et jeu exporté). Option de capture `--capture-heroic` (états `bonus` et `overview`) ajoutée à `main.gd`.

### v0.260 (publiée)

- **v0.260, bonus héroïques** (lot 4 du cadrage, MAJ-115, fiche `design/Bonus_heroiques_v0260.md`, validés par le porteur le 27 novembre 2026) : quinze bonus ajoutés à `Campaign.BONUSES` (codes 60 à 74, rareté `heroic`, champ `chapter` ; `HEROIC_FIRST`, `heroic_bonuses_for`, `HEROIC_OFFER_WAVES` [4, 8]) ; les tirages ordinaires ne parcourent que les codes 0 à 59 ; `ValleyModel.configure_heroic_bonuses(chapter)`, carte héroïque dans `_draw_offers`, constantes `H_*`, `hero_slot`, `_heroic_spawn`, `_spread_plague`, Muraille, Forge, Pacte, Arsenal ; champ `heroic_bonus_chapter` du rapport (rejeu ≥ 0.260) ; rareté « Héroïque » en ambre dans `main.gd` ; quinze notes ajoutées à `tests/reference_army.gd` (`design/essais/equilibre_bonus/v260/`) ; `tools/faction_study.gd` : `HEROIC_HP=normal`. Nouvelle suite `test_heroic_bonuses.gd` ; `test_bonus_catalogue`, `test_bonus_rarity`, `test_reference_wise` et `test_bonus_preview` adaptés aux 75 bonus.
- Mesure : notes des bonus héroïques entre 36 et 83 (en moyenne un bon rare, sous les épiques) ; en joueur avisé, l'Héroïque reste à 23 % de marge moyenne pour l'Alliance et 35 % pour la Horde, comme en v0.259 (`design/essais/equilibre_bonus/v260/`). Les bonus héroïques sont donc moins marqués que voulu au cadrage : question ouverte pour le porteur (les renforcer ou non), avant le calibrage (lot 5).
- Contrôles v0.260 : régression 154/154 (247 677 contrôles Godot, 17 tests Python), puis `test_bonus_preview.gd` renforcé et relancé seul (54 184 contrôles) ; paquet 1 050 cas et 672 contrôles de sources sur bureau caché ; captures des offres héroïques inspectées (sources et jeu exporté).

### v0.259 (publiée)

- **v0.259, cumul des nouveautés de l'Héroïque** (lot 3 du cadrage, MAJ-114, fiche `design/Cumul_nouveautes_v0259.md`, règles validées par le porteur le 26 novembre 2026) : nouveau `scripts/heroic_recalls.gd` (rotation `plan`, table des attaquants) ; `CampaignCatalogue.biome_affix`, `recalled_affix`, `recalled_attackers`, `recall_text` ; le combat accepte un second affixe (`recalled_affix`, `configure_recalled_affix`, `affix_of`, `affix_shift` −6 s, `recall_next`, validation `valid_affix`) et des attaquants rappelés (`recalled_attackers`, `extra_groups`) ; la vue dessine chaque affixe actif et un bandeau par affixe (`affix_banner_for`) ; rapport `recalled_affix` / `recalled_attackers` (rejeu ≥ 0.259) ; bloc « Rappels de l'Héroïque » de l'écran de campagne ; ligne d'affixe de `main.gd` ; option de capture : une variante de mission ouvre cette mission dans l'onglet `--capture-difficulty` ; `tools/faction_study.gd` : `HEROIC=1` (complet), `champ`, `hp`. Nouvelle suite `test_heroic_recalls.gd`.
- Mesure de l'Héroïque complet (`design/essais/equilibre_bonus/v259/`) : le cumul coûte en moyenne 10 points de marge (Alliance) et 15 (Horde) sur les missions encore gagnables, surtout aux chapitres 4 à 7 ; missions perdues par toutes les compositions sur 40 : 28 et 23 (27 et 22 en v0.258), 27 et 19 en joueur avisé. À partir du chapitre 11, tout reste perdu à cause des PV × 1,3 uniformes : le lot 5 (calibrage) est indispensable.
- Contrôles v0.259 : régression 153/153 (252 514 contrôles Godot, 17 tests Python), paquet 1 050 cas et 672 contrôles de sources sur bureau caché, captures du cumul inspectées (sources et jeu exporté : missions héroïques 23, 44 et 101, écran de campagne). Travail interrompu le 26 novembre au soir (extinction du PC), repris et publié le 27.

### v0.258 (publiée)

- **v0.258, champions mutants de l'Héroïque** (lot 2 du cadrage, MAJ-113, fiche `design/Champions_mutants_v0258.md`, liste validée par le porteur le 25 novembre 2026) : nouveau `scripts/champions.gd` (douze traits, `traits_for`, `trait_count`, `plan` à générateur propre), `ValleyModel.configure_champions(chapter)`, `champion_plan_for_wave`, `_make_champion`, `_champion_pulses`, `_champion_death`, relève du Revenant ; champ `champion_chapter` du rapport (rejeu ≥ 0.258) ; aura, pastilles et taille du Colosse dans `valley_view.gd` ; inspection et option de capture `--capture-seed=N` dans `main.gd` ; infobulle héroïque de `campaign_screen.gd` ; `tools/faction_study.gd` accepte `HEROIC=hp|1` (51 points de talent). Nouvelle suite `test_champions.gd`. Icônes demandées à Codex (`TODO_VISUELS.md`, boîte du 26 novembre).
- Mesure de l'Héroïque (`design/essais/equilibre_bonus/v258/`) : avec PV × 1,3 uniformes, l'Héroïque est plus facile que le Normal aux premiers chapitres (51 points de talent) et presque perdu partout à partir du chapitre 7 (Alliance) ou 11 (Horde), même en joueur avisé (`POLICY=refwise` : 3 et 4 missions sur 40 dans la cible, 23 et 15 perdues par toutes les compositions). Les champions coûtent de 3 à 20 points de marge (environ 8). Le lot 5 (calibrage) est nécessaire avant de juger l'Héroïque.
- Contrôles v0.258 : régression 152/152 (250 120 contrôles Godot, 17 tests Python), paquet 1 050 cas et 671 contrôles de sources sur bureau caché, captures de champions inspectées (sources et jeu exporté, Alliance et Horde). Dans une meute serrée, l'aura d'un champion se voit mal (signalé à Codex).

### v0.257 (publiée)

- **v0.257, socle des difficultés** (lot 1 du cadrage, MAJ-112, fiche `design/Difficultes_socle_v0257.md`) : identifiants `heroic.NNN` / `mythic.NNN` (`CampaignCatalogue.difficulty_for`, `difficulty_open`, `difficulty_playable`, `reward_po_for`, `reward_xp_for`, `faction_hp_percent(…, difficulty)`, `HEROIC_HP_PERCENT` 130 provisoire, `HEROIC_PO_PERCENT` 150), `MetaProfile.campaign_status(faction, difficulty)` et `campaign_statuses`, onglets de `campaign_screen.gd`, `ValleyModel.difficulty` / `configure_difficulty`, champ `difficulty` du rapport (rejeu ≥ 0.257), `MAX_ENEMY_HP_PERCENT` 800, option de capture `--capture-difficulty=N`. Nouvelle suite `test_difficulties.gd`. Prochain lot proposé : champions mutants (liste des traits à soumettre au porteur d'abord).
- Contrôles v0.257 : régression 151/151 (249 930 contrôles Godot, 17 tests Python), paquet 1 050 cas et 670 contrôles de sources sur bureau caché, captures des onglets et d'une partie héroïque inspectées (sources et jeu exporté). Les 17 suites qui vérifiaient la limite de 400 % de PV la vérifient à 800 %.

### v0.256 (publiée)

- **Cadrage Héroïque et Mythique (GDD 0.95, jeu 0.256 inchangé)** : décisions du porteur du 25 novembre 2026 et propositions à confirmer dans `design/Cadrage_Heroique_Mythique_2026-11-25.md` (MAJ-111, O-014). Prochaine étape proposée : lot 1, socle des difficultés (progression par faction et difficulté, onglets, lancement en Héroïque, rapports).
- **v0.256, derniers réglages par renforts** (demande du porteur : « Derniers réglages », MAJ-110, fiche `design/Missions_renforts_v0256.md`) : `CampaignCatalogue.WAVE_REINFORCEMENTS` passe à 23 réglages (Alliance 13, 40, 132 et Horde 34, 43 ajoutés) ; `test_wave_reinforcements.gd` mis à jour. 391 réglages sur 398 dans la cible ; nouvelle base `design/essais/equilibre_bonus/v256/marges_campagne.json`. Restent hors cible : missions 2 et 3 des deux factions, Alliance 33 (au-dessus), Alliance 67 et Horde 40 (39,9 %).
- Contrôles v0.256 : régression 150/150 (249 877 contrôles Godot, 17 tests Python), garde des 28 suites sans défaite, paquet 1 050 cas et 670 contrôles de sources sur bureau caché.

### v0.255 (publiée)

- **v0.255, armée de référence en joueur avisé** (décisions du porteur : « Joueur avisé d'abord », « Garantie des tests seulement », MAJ-109, fiche `design/Reference_avisee_v0255.md`) : `tests/reference_army.gd` (`BONUS_VALUES`, `REROLL_BELOW`, `best_bonus`, `choose_bonus`) branché dans les 18 suites de la référence, dans `test_slate_campaign.gd` pour la Horde et dans `test_headwinds.gd` quand la composition est celle de la référence. Contrôles de budget de `test_marsh_campaign.gd` et `test_headwinds.gd` : or des bonus compté. Nouvelle suite `test_reference_wise.gd` ; option `POLICY=refwise` de `tools/faction_study.gd`. 21 coefficients de la Horde remontés ; 386 réglages sur 398 dans la cible ; nouvelle base `design/essais/equilibre_bonus/v255/marges_campagne.json`.
- Contrôles v0.255 : régression 150/150 (249 833 contrôles Godot, 17 tests Python), garde des 28 suites sans défaite, campagne remesurée, paquet 1 050 cas et 670 contrôles de sources sur bureau caché.

### v0.254 (publiée)

- **v0.254, bonus rééquilibrés** (décision du porteur : « Tout valider », MAJ-108, fiche `design/Bonus_reequilibres_v0254.md`) : `ValleyModel.rules_v254` (valeurs de R-02, R-20, R-21, R-23, R-24, R-25, R-37, R-39, R-40, R-60), `_trap_on_first_hit`, `_market_upgrade_factor` ; `Replay.rules_v254_for`. Textes des cartes dans `campaign_data.gd` et `main.gd`. Nouvelle suite `test_bonus_values_v254.gd` ; tests de bonus mis aux nouvelles valeurs. Recalage : 62 coefficients (dont 23 baissés par la garde de l'armée de référence), `BELOW_CURVE_MISSIONS` suit les coefficients. 379 réglages sur 398 dans la cible ; nouvelle base `design/essais/equilibre_bonus/v254/marges_campagne.json`.
- Le poids du tirage baisse peu (écart entre tirages 78 et 77 points) : épiques et rares forts, et stratégie de référence sans relance.
- Contrôles v0.254 : régression 149/149 (249 818 contrôles Godot, 17 tests Python), campagne remesurée et garde des 28 suites, paquet 1 050 cas et 670 contrôles de sources sur bureau caché, cartes des dix bonus capturées dans les deux factions. Le rejeu rétablit les textes d'avant la v0.254 (`Replay.BONUS_TEXTS_V253`) ; tolérance d'un millionième sur la fin du boss dans `test_boss_report.gd` et `verify_windows_export.py`.

### v0.253 (publiée)

- **v0.253, offres de bonus utiles** (décisions du porteur : « Offres utiles seulement », puis « Garder et recaler l'Alliance », MAJ-107, fiche `design/Offres_utiles_v0253.md`) : `ValleyModel.bonus_useful`, `_useful_substitute`, `rules_v253` ; `Replay.rules_v253_for`. Nouvel outil `tools/bonus_study.gd` (bonus imposé au premier choix de la référence) et option `V252` de `tools/faction_study.gd`. Nouvelle suite `test_useful_offers.gd`. Recalage : 57 coefficients de l'Alliance (+1 à +7), Alliance 64 sortie de `BELOW_CURVE_MISSIONS`. 386 réglages sur 398 dans la cible ; nouvelle base `design/essais/equilibre_bonus/v253/marges_campagne.json`.
- Piste ouverte, non retenue : bonus faibles ou trop forts (vrai levier du poids du tirage) ; second recalage de l'Alliance vers sa marge d'avant (63 % contre 55 %).
- Contrôles v0.253 : régression 148/148 (249 807 contrôles Godot, 17 tests Python), campagne remesurée (398 réglages) et garde des 28 suites de campagne, paquet 1 050 cas et 670 contrôles de sources sur bureau caché, offres de bonus inspectées dans les deux factions.

### v0.252 (publiée)

- **v0.252, renforts de vague** (demande du porteur : « attaque ce sujet », MAJ-106, fiche `design/Missions_renforts_v0252.md`) : `Campaign.groups_for`, `valid_reinforcements`, `ValleyModel.wave_reinforcements` et `configure_wave_reinforcements`, `CampaignCatalogue.WAVE_REINFORCEMENTS` et `wave_reinforcements(number, faction)`. Rapport : champ `wave_reinforcements`, refusé au rejeu avant la v0.252. Outil : `REINFORCE` dans `tools/faction_study.gd`. Nouvelle suite `test_wave_reinforcements.gd`. 392 réglages sur 398 dans la cible ; restent au-dessus A2, A3, H2, H3 (prise en main) et H23, H39 (référence). Données : `design/essais/equilibre_bonus/v252/` (`marges_campagne.json` est la nouvelle base).
- Son : en attente de longue durée sur décision du porteur du 24 novembre 2026 (O-019) ; ne plus le proposer.
- Contrôles v0.252 : régression 147/147 (237 586 contrôles Godot, 17 tests Python), paquet 1 050 cas et 670 contrôles de sources sur bureau caché, captures du jeu exporté inspectées sur 180 (deux factions), 11, 38 et 41 (Horde). `verify_windows_export.py` lit désormais `WAVE_REINFORCEMENTS` pour la préparation de mission (ordre et première vague des ennemis).

### v0.251 (publiée) et finales remesurées (GDD 0.89)

- **Finales remesurées (GDD 0.89, jeu 0.251 inchangé)** : le porteur a choisi « Clore la question ». O-016 et O-018 sont closes (MAJ-105, fiche `design/Finales_remesure_v0251.md`). Les vingt finales de la Horde sont dans la cible ; l'armée de référence dépend du tirage des bonus (tirage 8 : 85 victoires sur 200 côté Horde). Données : `design/essais/equilibre_bonus/v251/reference_trois_tirages.json`.
- Codex n'a plus de crédit jusqu'au 28 novembre 2026 environ (annonce du porteur) : aucun lot visuel n'arrivera d'ici là ; le Cor d'alarme (`1ceb2750`) reste en attente.

- **v0.251, ours mieux espacés après l'Éboulement** (décision du porteur : « Espacer les ours », MAJ-104, fiche `design/Missions_mines_ecart_eboulement_v0251.md`) : `ROCKFALL_HOLD_GAP` 0,6 s, `rockfall_hold_gap` sur le modèle, `Replay.rockfall_hold_gap_for` (0,3 s avant la v0.251). Recalage `REBALANCE_PERCENT` : Horde 121 (163), Alliance 125 (126). 374 réglages sur 398 dans la cible. Données : `design/essais/equilibre_bonus/v251/`.
- Contrôles v0.251 : régression 146/146 (237 183 contrôles Godot, 17 tests Python), paquet 1 050 cas et 670 contrôles de sources sur bureau caché, captures du jeu exporté inspectées sur 121, 125 et 128.

### v0.250 (publiée)

- **v0.250, Crue et Vapeurs toxiques dessinées** (demande du porteur : « Oui, intègre-les », MAJ-103) : `art/codex` fusionnée jusqu'à `1aeca7ee`. `valley_view.gd` : `_draw_flood`, `unique_segments`, `flood_level`, `flood_edge_alpha`, `_draw_miasma_sheets`, `miasma_alpha`, `miasma_pool_scale`. Contrôles dans `test_biome_affixes.gd`. Aucune règle ni valeur d'équilibrage modifiée.
- Contrôles v0.250 : régression 146/146 (237 182 contrôles Godot, 17 tests Python), paquet 1 050 cas et 670 contrôles de sources sur bureau caché, captures du jeu exporté inspectées dans les deux factions sur 4, 11, 51 et 58.
- `art/codex` contient après `1aeca7ee` le Cor d'alarme (`1ceb2750`), en attente de l'avis du porteur : ne pas fusionner sans sa demande.

### v0.249 (publiée)

- **v0.249, Éboulement et Drain d'âmes dessinés** (demande du porteur : « Oui, intègre-les », MAJ-102) : `art/codex` fusionnée jusqu'à `46260d90`. `valley_view.gd` : `rockfall_sheet`, `_draw_souldrain_sheets`, `_draw_soul_sheet`, `soul_point`. `valley_model.gd` : les événements `soul` portent `source_id` et `target_id`. `animation_library.gd` : `NON_ELIMINATION_EFFECTS`. Contrôles dans `test_rockfall.gd` et `test_biome_affixes.gd`. Aucune règle ni valeur d'équilibrage modifiée.
- Contrôles v0.249 : régression 146/146 (237 160 contrôles Godot, 17 tests Python), paquet 1 050 cas et 664 contrôles de sources sur bureau caché, captures du jeu exporté inspectées dans les deux factions sur 121, 134, 181 et 191.
- Signalement de Codex non tranché (O-017) : aux missions 121, 122, 125 et 128, les deux premiers ours sortent à 0,3 s d'écart après l'Éboulement et se lisent comme un seul.

### v0.248 (publiée)

- **v0.248, trois missions de la Horde durcies** (décision du porteur du 24 novembre 2026 : « Les trois hausses », MAJ-101, fiche `design/Missions_trop_faciles_v0248.md`) : `REBALANCE_PERCENT` des missions 34 (125), 37 (119) et 64 (104). Mesure : 374 réglages sur 398 dans la cible, aucun sous 40 %, 24 au-dessus. Données et scripts : `design/essais/equilibre_bonus/v248/`.
- Les 24 réglages restants ne rejoignent pas la cible par les PV : 10 basculent sous 40 % au point suivant, 14 sont limités par l'armée de référence. Le porteur garde la référence garantie.
- Contrôles v0.248 : régression 146/146 (237 135 contrôles Godot, 17 tests Python), paquet 1 050 cas et 656 contrôles de sources sur bureau caché, captures du jeu exporté inspectées sur les trois missions.

### v0.247 (publiée)

- **v0.247, marches de la Tortue et de l'Ours** (demande du porteur : « Oui, intègre-les », MAJ-100) : `art/codex` fusionnée jusqu'à `3b0163a9`, planches dans `assets/animations/enemy.neutral.turtle/` et `enemy.neutral.bear/`. Inclinaison de 13,3° dans `valley_view.gd` (`ROUTE_TILTED_WALKERS`, `route_tilt`, `route_tilted`, `route_tilted_bounds`), contrôlée dans `test_animation_library.gd`. Aucune règle ni valeur d'équilibrage modifiée.
- Contrôles v0.247 : régression 146/146 (237 135 contrôles Godot, 17 tests Python), paquet 1 050 cas et 656 contrôles de sources sur bureau caché, captures du jeu exporté inspectées dans les deux factions.
- **Suite (O-029)** : dessins des cinq attaquants et de la Braise par Codex (`TODO_VISUELS.md`), puis avis du porteur sur le ressenti.

### v0.246 (publiée)

- **v0.246, un attaquant par chapitre pair, étape 3** (décisions du porteur du 23 novembre 2026, MAJ-98 et MAJ-99, fiche `design/Attaquants_par_biome_v0246.md`) : `scripts/biome_attackers.gd` (définitions, vagues, règles), `valley_model.gd` (poussées `boost_*`, `_burst_golem`, `_steal_gold`, `_reachable_windows`, `planned_enemies`), `valley_view.gd` (monticule de la taupe, traits de vitesse, éclatement, vol), `campaign_catalogue.gd` (`BIOME_ATTACKER_SETS`), `test_biome_attackers.gd`. Données et scripts : `design/essais/equilibre_bonus/v246/`.
- Mesure finale : 371 réglages sur 398 dans la cible, aucun sous 40 %, 27 au-dessus de 70 %. 26 réglages sous la courbe de base, acceptés par le porteur.
- Contrôles v0.246 : régression 146/146 (237 110 contrôles Godot, 17 tests Python), paquet 1 050 cas et 651 contrôles de sources sur bureau caché, 30 captures de combat inspectées dans les deux factions.

### v0.245 (publiée)

- **v0.245, un affixe par biome, étape 2** (décisions du porteur du 23 novembre 2026, MAJ-94 à MAJ-97, fiche `design/Affixe_par_biome_v0245.md`) : `campaign_catalogue.gd` (`NEW_BIOME_AFFIXES`, rythme, `REBALANCE_PERCENT`, `BELOW_CURVE_MISSIONS`), `campaign_data.gd` (noms et descriptions), `valley_model.gd` (crue en temps fermé, boucliers, bonds, drain), `valley_view.gd` (effets provisoires dessinés par le code), `test_biome_affixes.gd`. Données et scripts : `design/essais/equilibre_bonus/v245/`.
- Mesure finale : 379 réglages sur 398 dans la cible, aucun sous 40 %, 19 au-dessus de 70 %. 27 réglages sous la courbe de base, acceptés par le porteur.
- Contrôles v0.245 : régression 145/145 (236 108 contrôles Godot, 17 tests Python), paquet 1 050 cas et 650 contrôles de sources, 88 captures de combat inspectées dans les deux factions.
- **Fenêtres de jeu (consigne du porteur, 23 novembre 2026)** : `verify_windows_export.py --background` s'exécute désormais sur un bureau Windows caché (`prototype/tests/hidden_desktop.py`). Pour toute autre capture ou `visual_regression.py`, passer par `python prototype/tests/hidden_desktop.py <commande>`. Ne plus ouvrir de fenêtre visible sans accord du porteur. `AGENTS.md` décrit encore l'ancien mode : à modifier seulement avec son accord.
- Outil de capture : variante `ford<N>play` (missions 2 à 20) et stratégie fixe de la Horde adaptée à la Crue.

### v0.244 (publiée)

- **v0.244, un affixe par biome, étape 1** (décision du porteur du 23 novembre 2026, MAJ-91 à MAJ-93, fiche `design/Affixe_par_biome_v0244.md`) : `campaign_catalogue.gd` (`BIOME_FIRST_CHAPTER_AFFIXES`, `REBALANCE_PERCENT`, `BELOW_CURVE_MISSIONS`) ; `valley_model.gd` (`rockfall_held_times`, `_hold_spawns_for_rockfall`, prévision retardée) ; bandeau, dessin, fiche de mission (`affix_tag`) et rapport adaptés. La suite des Ardoises joue désormais la référence de la Horde. Données et scripts : `design/essais/equilibre_bonus/v244/`.
- Mesure finale (9 000 parties) : 96 cas sur 100 dans la cible ; hors cible Alliance 23 et 61, Horde 22 et 23. Huit cas sous la courbe de base, acceptés par le porteur (« Oui, baisse-les »).
- Contrôles v0.244 : régression 144/144 (234 230 contrôles Godot, 17 tests Python), paquet 1 050 cas et 650 contrôles de sources, 44 captures de combat inspectées dans les deux factions.

### v0.243 (publiée)

- **v0.243** (validation du porteur : « Oui, intègre-le ») : décor du Gué 1 à 20 (MAJ-90, lot `3feb9b09`, fusion jusqu'à `3feb9b09`). `DecorArt.FORD_ASSETS`, `FORD_OVERLAYS`, `ford_prop`, `ford_tree`, `ford_overlay` ; `valley_view.gd` dessine la rivière à la place de `_draw_valley_water`, le pont à la place de `_draw_valley_bridge`, les arbres fixes et les objets avec `_draw_scaled_piece`. Contrôles dans `test_decor_art.gd` (39 207). GDD 0.80.
- Contrôles v0.243 : régression 144/144 (232 399 contrôles Godot, 17 tests Python), paquet 1 050 cas et 650 contrôles de sources, missions 1 à 10 inspectées en préparation dans les deux factions (11 à 20 : mêmes cartes, sans capture de jeu dédiée).
- Plus aucun lot de décor en attente du porteur côté Claude Code.

### v0.242 (publiée)

- **v0.242** (validation du porteur : « tous », puis lot 46–50 confirmé), fusion de `art/codex` jusqu'à `933da20` :
  - `DecorArt.REWORKED_MAPS` est vide : décor des chapitres 10 et 16 à 20 actif (MAJ-84). `test_decor_art.gd` contrôle aussi les marges des décors mine, sky, coast et necro (38 177 contrôles).
  - Marais 41 à 60 (MAJ-85, lot 51–60 validé ensuite par le porteur) : `marsh_art.gd` (`POOL_LAYERS`, `pool_layer`, `prop_key`, `prop_texture`) ; `valley_view.gd` dessine le calque à la place de `draw_ground` et les pièces dans `MarshArt.bounds`. Les PNG sont au double de la taille d'affichage. Rangées compactes des effets de boutique (MAJ-86, lots `815fc15` et `eb15ffb` validés) : `badge_compactness`, `blend_compactness`, `badge_compactness_now` (état `_badge_blend` par ennemi, vidé au changement de modèle), contrôles dans `test_shop_effects.gd` (174).
  - Relève du Revenant (MAJ-87, lot `7cdfeaf`) : le modèle note `risen_distance` (observation), la vue dessine l'ennemi à `display_distance` (appui fixe 0,27 s puis raccord `rise_weight` jusqu'à la durée de `rise`). Contrôles dans `test_revenant.gd` (44).
  - Éclat des capitaines de garnison (MAJ-88, lot `17c7c760`, fusion jusqu'à `e33a0154`) : `GARRISON_GLINT_ID`, `merge_glint`, `glint_scale` dans `_draw_eliminations`, à la place des particules du type 10. Contrôles dans `test_elimination_effects.gd` (55).
  - Décor des Ardoises 21 à 40 (MAJ-89, lot `6ecb5d3`, fusion jusqu'à `e4d7eee3`) : `DecorArt.SLATE_ASSETS`, `SLATE_MAPS`, `slate_prop`, dessinés dans `_draw_terrain_detail`. Contrôles dans `test_decor_art.gd` (38 827).
  - Décor du Gué 1 à 20 (`3feb9b09`) : **non fusionné**, en attente de l'avis du porteur.
- Contrôles v0.242 : régression 144/144 (232 019 contrôles Godot, 17 tests Python), paquet 1 050 cas et 643 contrôles de sources ; captures de préparation inspectées (Ardoises, marais, chapitres 10 et 16 à 20). Repères compacts, relève du Revenant et éclat des capitaines : tests seulement, pas de capture.
  - GDD 0.79 (MAJ-84, MAJ-85), `.docx` régénéré.

### v0.241 (publiée)

- **v0.241** (lots de Codex validés par le porteur, fusion de `art/codex` jusqu'à `5ae3c06`) :
  - **Rafales des Vents contraires** (`208a6aa`) : `valley_view.gd::_draw_headwinds_sheet` (`headwinds_sheet_visible`, `headwinds_area`, `headwinds_frame`), dessinée avant le décor et les unités, en combat seulement, image donnée par `model.elapsed`. `_draw_headwinds` ne sert plus que de repli si la planche manque. Contrôles dans `test_headwinds.gd`.
  - **Dégâts des forteresses** (`c81b52a`) : `fortress_art.gd::DAMAGE` et `damage_overlay`, dessinés sur `body` avec la luminosité du bâtiment, avant la fumée et le roi. Fissure générique retirée. Six PNG déclarés dans les trois listes d'export. Contrôles dans `test_fortress_condition.gd`.
  - **Place commune du bandeau d'affixe** (MAJ-82, remplace MAJ-77) : `AFFIX_BANNER_AREA` = Rect2(395,24,430,34), fixe ; `affix_banner_shown()` renvoie faux tant que `top_notice_visible` est vrai, et `main.gd` règle ce drapeau sur `wave_notice.visible` dans `_update_interface`. Fiche `design/Place_bandeau_affixe_v0241.md`, contrôles dans `test_affix_banner.gd`.
  - **Décor du chapitre 15** activé (`sky_pontoon` à `sky_summit`, `60d2efe`). Restent inactifs : `garrison_*`, `sky_aerie` à `sky_throne` (`a1ba5d3`, pas de validation reçue), `coast_*` et `necro_*` (`8fb925c`, en attente du porteur). Bassins des marais 41 à 45 (`5ae3c06`) fusionnés, non branchés (en attente du porteur).
  - GDD 0.78 (MAJ-80 à MAJ-83), `.docx` régénéré : le script `docx20.py` lit maintenant la couverture et le titre de la section 56 dans le `.md`.
  - Après un `--import` de Godot, les `.import` des nouvelles images sont réécrits en fins de ligne LF, sans changer de contenu (`git diff` vide). Il faut les laisser ainsi. Les restaurer avec `git checkout` fait échouer l'export : Godot les réécrit pendant la compilation et l'exporteur signale `SOURCE_CHANGED`.
- Contrôles v0.241 : régression 144/144 (206 730 contrôles Godot, 17 tests Python), paquet 1 050 cas et 620 contrôles de sources ; captures du paquet inspectées : états de la forteresse, chapitre 15, bandeau et rafales (missions 31 à 40 et missions à affixe signalées). L'effacement du bandeau pendant l'annonce de vague n'est pas visible en capture (le mode capture n'affiche pas l'annonce) : vérifié par `test_affix_banner.gd` seulement.
- Place commune du bandeau (MAJ-82) validée par le porteur après publication (« c'est bon pour moi »).
- **O-028 tranchée** le 22 novembre 2026 (« Garder la cible », MAJ-79), consignée hors version (commit `1b437f5`).

### v0.240 (publiée)

- **v0.240** (correction demandée par le porteur, « Oui, corrige-le ») : étiquettes d'entrée écartées les unes des autres en préparation (`valley_view.gd::separate_entry_labels`, appelée par `entry_label_layouts`, MAJ-78). Une étiquette qui touche une étiquette déjà posée prend la place collée (4 px) à gauche, à droite, au-dessus ou au-dessous la plus proche de son origine, dans `ENTRY_LABEL_ZONE` et hors de `AFFIX_BANNER_HUD`. Plus aucun chevauchement sur 391 cas (114 missions à plusieurs entrées × chaque entrée principale possible) ; déplacements ≤ 40 px, presque tous verticaux ; au combat, 8 étiquettes descendent d'1 px, bandeau inchangé. Contrôles dans `test_affix_banner.gd` (`verify_entry_labels_apart`, 4 113 contrôles au total). 20 captures de préparation inspectées (missions 60, 70, 84, 97, 117, 134, 138, 170, 186, 200, deux factions).
- Contrôles v0.240 : régression 144/144 (206 454 contrôles Godot, 17 tests Python), paquet 1 050 cas et 597 sources, préparation des 38 missions touchées inspectée dans les deux factions.
- Correction du `.docx` : celui de la v0.240 portait encore « Version 0.76 | Jeu de référence 0.239 » en couverture (ligne écrite en dur dans le script de régénération) ; la couverture est désormais lue dans l'en-tête du `.md`.

### v0.239 (publiée)

- **v0.239** : Chef de guerre vétéran (type 45, lot `2199f08`) branché : hache `hache_chef_guerre_v001.png` (`WARVETERAN_*`, `_draw_warveteran_axe`), lâchée à 0,40 s, départ à 48° et un tour sur un vol rectiligne. Balliste royale (type 38, lot `6b93bd1`) et Baliste de guerre (type 43, lot `8372ff5`) : validées par le porteur d'après la boîte de Codex mais jamais branchées, ajoutées ici (carreau de siège existant à 0,32 s depuis le rail, vol rectiligne pour `BOLT_TYPES`). Repères dans `SINGLE_MUZZLES`, impact seul derrière le repère (`NO_FLIGHT_TYPES`) ; contrôles dans `test_shop_effects.gd` (157).
- **Décor refait des chapitres 11 à 14** (missions 101 à 140) : 40 identifiants retirés de `DecorArt.REWORKED_MAPS` (lots `a317885`, `f438dd5`, `23713fc`, `f2a2d99`, validés par le porteur). Restent désactivés : `garrison_*` (le décor `60d007d` est fusionné dans `decor.json` mais attend l'avis du porteur), `sky_*`, `coast_*`, `necro_*`. Le lot des îles flottantes `60d2efe` n'est **pas** fusionné (attend l'avis du porteur).
- **Bandeau d'affixe** (`valley_view.gd::affix_banner_area`, MAJ-77) : il évite les étiquettes d'entrée et le bloc d'informations en haut à droite (`AFFIX_BANNER_HUD`, fiche d'ennemi au survol). Sur 116, 117, 120, 134 et 140, il passe juste au-dessus de « Entrée 1 ». Contrôles dans `test_affix_banner.gd` (325).
- **O-028** : mesure du joueur avisé sans voyance (`tools/faction_study.gd`, `POLICY=wise`), fiche `design/Joueur_avise_v0239.md`. Meilleure marge 84 % (Alliance) et 80 % (Horde), contre 55/57 % en première offre et 89/91 % avec voyance. Recommandation donnée au porteur : garder la cible actuelle pour le mode normal et se servir de cette mesure pour les difficultés supérieures (O-014). Décision du porteur le 22 novembre 2026 : « Garder la cible » (MAJ-79).
- Contrôles v0.239 : régression 144/144 (202 666 contrôles Godot, 17 tests Python), validateur 62 dossiers, paquet 1 050 cas et 597 sources, 54 captures des gestes, bandeau (116, 120, 134, 140) et décor des chapitres 11 à 14 inspectés dans les deux factions.
- **Défaut antérieur relevé** : en préparation, quand les nombres d'ennemis s'affichent, des étiquettes d'entrée voisines se chevauchent (`entry_label_layouts` n'évite pas les collisions) : 46 cas sur 38 missions, chapitres 6 à 20 (ex. 134 : « Entrée 2 » cache le nombre de « Entrée 1 »). Corrigé en v0.240.

### v0.238 (publiée)

- **v0.238** : Poseur de mines (type 42, lot `9aae568`) branché : `SINGLE_MUZZLES`, `NO_FLIGHT_TYPES`, `RUNE_TEXTURE`, `_draw_rune_disc` ; contrôles dans `test_shop_effects.gd`. Gobelin des braises (type 44, lot `d9fea47`) : `KAMIKAZE_TYPE`, braise orientée (`ember_shard_rotation`), badge de volatilité à l'impact (`shot.volatile` noté par le modèle, `effect_display_pending`, généralisation de `loot_display_pending`). 135 contrôles. Régression 144/144 (197 425 contrôles Godot, 17 tests Python), validateur 59 dossiers, paquet 1 050 cas et 586 sources, 36 captures inspectées. Lot du Gobelin pris par `git archive` (fusion de `art/codex` faite après le commit).

### v0.237 (publiée)

- **v0.237** : Vétéran royal (type 40) et Pillard gobelin (type 41) branchés (`SINGLE_MUZZLES`, `NO_FLIGHT_TYPES`, `PILLAGER_TYPE`, `_draw_token`). Badge de pillage du Pillard à l'impact : le modèle note `shot.loot` (`new`/`renewed`, sans effet sur le combat), la vue l'affiche via `loot_display_pending`. Contrôles dans `test_shop_effects.gd` (113). Régression 144/144 (197 401 contrôles Godot, 17 tests Python), validateur 57 dossiers, paquet 1 050 cas et 576 sources, 36 captures inspectées.
- Attention : une fusion de `art/codex` refusée pendant la vérification a réécrit les fins de ligne de fichiers modifiés (LF vers CRLF) et cassé la comparaison des sources du paquet ; ne pas fusionner pendant une vérification.

### v0.236 (publiée)

- **v0.236, recalibrage terminé** (demande du porteur : « Finir l'équilibrage ») : table de départ pour les deux factions (cible 55 %, plafond de la référence de la mission), ajustée par dix suites de campagne par pas de 3 points (`scratchpad iter236`). Alliance : 12 missions relevées (chapitres 7 et 13 surtout) ; Horde : 9. Mesure : Alliance 54,7 % (185 missions dans la cible), Horde 58,5 % (174). Fiche : `design/Rebalancage_v0236.md`.
- **Choix de bonus guidé** dans `tools/faction_study.gd` (`POLICY=look`, copie exacte de partie `_clone`, vérifiée sur dix parties) : meilleure marge vers 90 % dans les deux factions, aucune mission perdue sur aucun tirage. La dépendance de la Horde au tirage vient de la stratégie « première offre ». Question au porteur (O-028) : faut-il viser la cible avec un joueur qui choisit bien ses bonus ?
- Contrôles v0.236 : régression 144/144 (197 379 contrôles Godot, 17 tests Python), validateur 55 dossiers, paquet 1 050 cas et 568 sources, 126 captures des gestes inspectées, PV de la mission 125 vérifiés dans les deux factions.
- **Gestes intégrés** : types 32 (Prêtre, trois vues `PRIEST_*`), 33 (Chamane, feu follet), 34 (Totem, impulsion et losange à 0,42 s), 35 (Ancien, onde), 36 (Marchand, pièce), 37 (Piégeur, cartouche en arc), 39 (Alchimiste, fiole ambrée). Repères dans `SINGLE_MUZZLES` ; losange différé généralisé (`MARK_DISPLAY_DELAYS`, `mark_display_pending`). Le Vétéran royal (`design/essais/gestes_combat/veteran_royal/`) n'est pas branché.

### v0.235 (publiée)

- **v0.235** (décision du porteur du 21 novembre 2026 sur O-028 : « Changer la référence ») : composition de référence des suites de campagne centralisée dans `prototype/tests/reference_army.gd` (`types(faction, mission)`, `first_talent(faction, mission)`). Horde : deux haches et un chaman (arbre 0) jusqu'à la mission 70, **deux sapeurs et un chaman (arbre Démolition, premier talent 10) à partir de la mission 71**. Alliance inchangée. Suites passées dessus : les 15 chapitres `test_*_chapter.gd`, `test_drowned.gd`, `test_marsh_campaign.gd` ; outils `faction_study.gd` (`REFONLY`, `OLDREF=1` pour l'ancienne référence), `difficulty_curve.gd`, `sim_map_candidates.gd`. Les Ardoises (`test_slate_campaign.gd`) et les Vents contraires (`test_headwinds.gd`) gardent leurs stratégies par mission (chapitres 3 et 4, avant la bascule).
- Les suites des chapitres 4, 7 et 13 (`test_headwinds.gd`, `test_volcanic_chapter.gd`, `test_mine_chapter.gd`) jouaient avec les anciennes règles de bonus (`rules_v232 = false`) : elles jouent maintenant les règles actuelles. C'était la cause principale des chapitres 7 et 13 trop faciles pour la Horde.
- Coefficients de la Horde recalculés pour les missions 31-40 et 61-200 (`campaign_catalogue.gd`), puis ajustés par les suites (une passe, 5 missions abaissées de 4 points : 33, 34, 39, 111, 189). Alliance inchangée. Fiche : `design/Rebalancage_v0235.md` ; données : `reference_v235.json`, `table_v234_final.json`, `rebalance_table.json`, `parties_v235_horde_{7,8,9}.txt`.
- **Mesure** (18 000 parties de la Horde) : meilleure marge moyenne 58,7 % (69,4 % en v0.234), 174 missions dans la cible, 24 au-dessus, 2 en dessous. Limite : avec le tirage 8 et sans choix des bonus, 49 missions de la Horde sont perdues par toutes les compositions (9 pour l'Alliance).
- **Éclaireur-observateur (type 31)** : lot Codex `88784cf` fusionné (branche jusqu'à `82b9d31`). Planches dans `assets/animations/defender.alliance.observer/`. `valley_view.gd` : `SIGNAL_TYPES` (ni projectile ni impact), délai 0,32 s dans `LAUNCH_DELAYS`, `observer_mark_pending` (losange d'une marque nouvelle au geste pointé ; marques déjà visibles et Marque du chasseur conservées). Le modèle note sur le tir l'état de la marque posée (`shot.mark` = `new`/`renewed`), sans effet sur le combat. Contrôles dans `test_shop_effects.gd`.
- Contrôles : régression 144/144 (197 305 contrôles Godot, 17 tests Python), validateur 48 dossiers, paquet 1 050 cas et 537 sources ; 30 captures de l'Éclaireur inspectées ; PV des missions 75 et 125 vérifiés dans les deux factions. Publiée en préversion `v0.235`.
- GDD 0.72 (MAJ-72, O-028 mis à jour), `.docx` régénéré ; `AGENTS.md` : règle de la référence mise à jour suite à la décision du porteur.

### v0.234 (publiée)

- **v0.234** (demande du porteur du 21 novembre 2026, « Oui, équilibrer ») : PV d'ennemis recalibrés avec les règles de la v0.233. Coefficients de `REBALANCE_PERCENT` (`campaign_catalogue.gd`) remesurés sur trois tirages de bonus (7, 8, 9), grille par pas de 5 %, garde-fou de la composition de référence (≥ 25 % de marge), puis abaissés de 6 points là où une suite de campagne perdait (script d'itération : 4 passes). Mission 1 fixée à 100 % (format historique du rapport du Gué). Fiche : `design/Rebalancage_v0234.md` ; données : `design/essais/equilibre_bonus/calibrage_v233.json`, `reference_v233.json`, `rebalance_table.json`, `parties_v234_{7,8,9}.txt`.
- **Mesure** (36 000 parties) : meilleure marge moyenne Alliance 56,3 % (174 missions dans la cible), Horde 69,4 % (108 dans la cible, 90 au-dessus, 5 à 100 %). Les 90 missions de la Horde au-dessus de la cible sont bridées par la règle de la référence des tests (deux haches et un chaman doivent gagner) : question O-028 au porteur.
- **Lanceur de masse orc (type 28)** : lot Codex `5238ec8` fusionné (branche `art/codex` jusqu'à `649405d` ; l'essai de sarbacane de `649405d` reste dans `design/essais/`, non branché). Planches dans `assets/animations/defender.horde.maceman/`, projectile `assets/units/shop/masse_v001.png`, constantes `MACE_*` de `valley_view.gd` (départ 0,56 s, cinq repères, vol rectiligne, impact seul à bout portant). Contrôles dans `test_marksman_aim.gd`.
- **Mage de givre (type 30)** : lot Codex `43b95a7` fusionné (branche jusqu'à `5a5ac17` ; l'essai d'observateur reste dans `design/essais/`, non branché). Planches dans `assets/animations/defender.alliance.frostmage/` (vues nommées `attack`, `attack_up`, `attack_down`), cristal `assets/units/shop/eclat_givre_v001.png`, constantes `FROST_*` et `tilted_variant` de `valley_view.gd` (départ 0,36 s, repère par vue, cristal orienté sur le trajet, retourné avec la pose).
- **Sarbacane gobeline (type 29)** : lot Codex `112ffcd` (déjà fusionné avec le précédent). Planches dans `assets/animations/defender.horde.blowgun/`, constantes `BLOWGUN_*` et `drawn_pitch` (vue choisie sur l'angle réel du tube), dard du jeu à 0,24 s en ligne droite (sans la cloche de la famille 3).
- Messages de trois tests de campagne enrichis (mission et faction de l'échec) pour l'itération : `test_campaign_sample.gd`, `test_campaign_guidance.gd`, `test_marsh_campaign.gd`.
- Régression complète : 144/144, 197 278 contrôles Godot, 17 tests Python. Paquet vérifié (1 050 cas, 534 sources) ; 54 captures des gestes 28, 29 et 30 inspectées (limite : dard de la sarbacane plus pentu que le tube pour une cible presque verticale) ; publiée en préversion `v0.234`.
- v0.233 publiée : 60 bonus (16 rares, 8 épiques), tirage par rareté, une relance gratuite par partie (`design/Bonus_rarete_relance_v0233.md`).
- Outils : `tools/faction_study.gd` (`SEED`, `LEGACY`, `V232`, `POLICY`, `MISSIONS`, `FACTIONS`, `HPMUL`, `REFONLY`) ; captures d'offres imposées `--capture-offer=a,b,c`. Le lanceur de tests ne crée plus de console (`CREATE_NO_WINDOW`).
- Reste à intégrer côté code : les gestes des types 31 à 47 (l'Éclaireur-observateur, type 31, est en essai chez Codex) à mesure que Codex les livre. Décor des cartes refondues (chapitres 10 à 20) à redessiner par Codex : désactivé dans `DecorArt.REWORKED_MAPS` en attendant.

## Prochaines étapes possibles

- Visuels (Codex) : attendre le retour du porteur sur le pilote avant de poursuivre la mission d'ensemble dans `TODO_ANIMATIONS_UNITES.md` et l’habillage dans `TODO_VISUELS.md`.
- Code (Claude Code) : les missions 101 et suivantes ne donnent plus d'XP dans le design retenu : cadrage à faire avec le porteur avant de développer (voir `design/Cadrage_campagne_2026-10-29.md`). Le cadre d'animation est livré (v0.174) : Codex peut commencer par le pilote : consigne prête à lancer dans `PILOTE_CODEX.md` (archer elfe + guerrier orc), vue d'ensemble dans `TODO_ANIMATIONS_UNITES.md`.
- Visuels (Codex) : voir `TODO_VISUELS.md`, en particulier tout l'habillage volcanique.

## Questions ouvertes pour le porteur

- **Éruptions** : valeurs (4 s toutes les 12 s depuis la v0.245, 3 s d'avertissement) à confirmer en jeu ; choix visuel lave ou cendres délégué à Codex avec recommandation (voir `TODO_VISUELS.md`).
- **Courbe de difficulté du chapitre 7** : le Pont d'Obsidienne (66) est la carte la plus dure des deux factions (7 et 12 victoires sur 108 avec l'armée de chaque arbre), alors que le Seuil des Cendres, les Coulées Figées et le Cœur du Volcan côté Horde sont presque toujours gagnés. À lisser ?
- **Unités chères** : les arbres du mage et du chaman supposent d'acheter cette unité (100 or) à l'ouverture. Si les joueurs achètent d'abord les unités peu chères, ces arbres seront moins rentables.
- Équilibrage à confirmer en jeu : talents des deux factions, chapitres 4 à 7. Les chapitres 1 à 3 n'ont pas été remesurés avec les talents abaissés de l'Alliance (leurs tests de campagne passent).
