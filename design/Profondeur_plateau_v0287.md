# Profondeur du plateau (v0.287)

**Statut.** Règle du porteur du 1er décembre 2026 (MAJ-142, `AGENTS.md`) ; audit visuel demandé le même jour (`Audit_profondeur_v0286.md`) ; application demandée à sa suite : « Oui, corrige tout ». Les choix de détail ci-dessous sont des habillages de prototype à confirmer.

- **Forteresse, souverain, drapeau, arbres, rochers, ruines et pièces de décor** : dessinés dans le même ordre que les unités, chacun à son appui au sol. Un ennemi ou un défenseur plus éloigné passe derrière.
- **Voiles et liserés d'annonce** (tempête, brume, vents, drain d'âmes), anneaux de portée, losanges : sous tous les volumes. Le château et les décors restent nets, comme les unités.
- **Ennemis qui tombent** : leur silhouette reste à leur place, derrière un défenseur plus proche.
- **Tirs** : le projectile va de la profondeur du tireur à celle de la cible ; l'impact suit la cible, même si elle a avancé ; le cercle d'un effet de zone est à plat sur le sol.
- **Éruptions** : alerte juste avant le défenseur de l'emplacement visé, cendres juste après ; ni l'une ni les autres sur un défenseur plus proche.
- **Ombres, givre, auras et anneau d'inspection** : à plat, sous toutes les silhouettes.
- **Âmes, cor d'alarme, explosions volatiles, remous, éclatement du Golem, amas de l'Éboulement, anneau de charge, trait de la Tortue** : à leur appui.
- **Braises et bonds** : la hauteur du dessin ne change pas la profondeur.
- **À plat, inchangés** : vapeurs toxiques et volutes du Drain d'âmes.
- **Pastille de niveau** : sur 40 missions, celle d'un défenseur placé juste derrière la forteresse aurait été cachée ; elle passe à gauche, ou à hauteur d'épaule (habillage de prototype à confirmer).
- **Rendu seulement** : aucune règle, aucune valeur ne change.

![Combat, avant et après](essais/profondeur_v0287/Combat.png)

![Forteresse, avant et après](essais/profondeur_v0287/Forteresse.png)

![Autres éléments, avant et après](essais/profondeur_v0287/Autres.png)

## Fonctionnement

- `valley_view.gd` : `_draw` dessine les calques à plat, puis les marques au sol (`_flat_marks`), puis une seule file de volumes (`_stage`), enfin l'interface. `_at(profondeur, rang, famille, dessin)` range un élément ; `stage_before` les ordonne.
- **Profondeur** : hauteur à l'écran de l'appui au sol. À égalité : volume fixe ou effet posé au sol (`STAGE_BEHIND`), unité (`STAGE_UNIT`), effet attaché (`STAGE_ABOVE`).
- **Forteresse** : triée à `fortress_center` ; la cour et le libellé restent à plat.
- **Projectile** : profondeur interpolée entre tireur et cible ; à moins de 30 px de son départ, il reste devant son tireur (`SHOT_MUZZLE_REACH`). Coups de contact, éclairs et traits qui relient tireur et cible : profondeur du plus proche des deux.
- **Impact** : profondeur de la cible vivante ou qui tombe (`hit_depth`) ; pour une cible secondaire, l'ennemi blessé par ce tir le plus proche du point.
- **Nouvel élément du plateau** : le ranger par `_at` avec son appui, jamais par une passe fixe. `test_board_depth_v287.gd` refuse les familles inconnues et les passes fixes connues.

## Contrôles

- Régression complète : 172 suites sur 172, 342 503 contrôles Godot, 17 tests Python. Nouveau test `test_board_depth_v287.gd` (17 126 contrôles) : 200 cartes dans les deux factions, dix vraies parties Héroïques, bonds, Braises, tirs, aperçu d'achat, ordre du dessin. Treize défauts introduits exprès sont tous détectés. Deux anciens tests lisaient le code du dessin (`test_elimination_effects.gd`, `test_headwinds.gd`) : adaptés.
- **Combat inchangé** : `valley_model.gd` n'est pas modifié.
- **Image contrôlée au pixel** : 20 688 images de vagues Héroïques (200 missions, deux factions) du code final, comparées à la copie triée de l'audit, sans les tirs, sans l'ombre des ennemis qui tombent et sans le déplacement de la pastille ; 20 576 identiques. Les 112 autres s'expliquent : anneau de charge, âmes en vol, trait de la Tortue et ombre de la Taupe, que l'audit ne triait pas, et ordre de deux éléments au même appui. Les plus grands écarts de chaque cause ont été regardés.
- **Tirs lisibles** : sur 2 531 images de combat, la part visible des projectiles et des impacts est de 101 % de celle de la v0.286 ; aucune image n'en perd la moitié.
- **Fluidité** : 8,1 à 9,6 ms par image avec 60 ennemis, contre 7,8 à 9,6 ms en v0.286 (0,3 ms de plus en moyenne).
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). 1 049 captures comparées à celles de la v0.286 : 474 identiques, les plus changées regardées.
- Comparaison visuelle sur le jeu exporté : 251 captures, 51 changées, toutes regardées (impacts visibles sur leur cible, forteresse nette sous les voiles, pastille de niveau déplacée, ennemis qui tombent à leur place ; une seule, celle du Paladin en mission 171, relève de sa respiration). 63 références renouvelées (les 51 et le reste de leurs séries), puis 251 sur 251 au recontrôle, sans autre charge sur le PC.
- Aucun essai en jeu par le porteur à ce stade.

## Limites

- Une unité qui passe derrière la forteresse est en partie cachée : un ennemi ordinaire à moitié au plus sur 0,4 case (24 missions), les plus petits presque entièrement sur 0,5 case au plus (34 missions). Leur barre de vie suit, comme elle suivait déjà derrière une unité.
- Un volume n'a qu'un appui : aucune pièce actuelle n'enjambe une route. Une pièce à plusieurs appuis demanderait d'être découpée.
- Les mots « ENTRÉE » (86 cartes) et « FORTERESSE » restent sous les unités, comme avant. Passés au-dessus en v0.288 (`Libelles_plateau_v0288.md`).
- La pastille de niveau de la mission 122 reste à droite : aucune place n'y est entièrement libre, et celle-ci n'est cachée qu'à 13 %.
