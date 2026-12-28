# Décors des biomes : plateaux en relief

**Demande du porteur, 27 décembre 2026.** S'inspirer de la façon dont *Dofus* dessine ses cartes et ses donjons, « avec un 3D qui tire vers le bas », pour tous les biomes. Pilote choisi le même jour : « Oui, le Gué d'abord ». Il souhaite aussi des silhouettes de plateau différentes selon les missions (relayé par Codex le même jour). On reprend le principe, pas les motifs, les personnages ni le logo de *Dofus* : nos sculptures sont originales.

**Décision du porteur, 27 décembre 2026.** Le décor du Gué est bon : « hormis cela, c'est bon pour moi ». La réserve est la règle suivante, relayée par Codex : une concordance systématique entre les dalles et les chemins des attaquants, pour tous les biomes.

**État** : les dix cartes du Gué ont leur silhouette, assemblée par le jeu avec les dessins de Codex (`423aa3b1`, `e25ee15e`). Les chemins suivent les dalles dans les dix biomes. Publié en v0.348 à la demande du porteur (« Oui, publie », 27 décembre). Aucun autre biome n'a de plateau en relief. La cascade et la cour dallée sont des propositions de Codex, branchées ; le porteur ne les a pas encore vues en jeu.

## Dalles et chemins : la règle

- Une dalle est centrée sur chaque pas entier du chemin. Ses joints tombent aux demi-entiers. Les attaquants marchent au milieu des dalles.
- La règle vaut telle quelle partout : les 181 cartes ont des sommets de chemin entiers, et tous leurs segments suivent une rangée de dalles.
- La chaussée est dessinée dalle par dalle (`road_tiles.gd`). Deux couloirs voisins gardent un trait sombre entre eux ; 70 cartes sont dans ce cas.
- Les biomes sans plateau en relief suivent la même règle : leur quadrillage a été décalé d'une demi-case. Aux bords du plateau, une demi-dalle est normale.
- Teintes de la chaussée : habillage de prototype à confirmer. Celles du Gué servent partout, sauf aux marais, qui gardent leur pierre grise.
- Le déplacement des attaquants, les portées, les clics et l'équilibrage n'ont pas changé. Les emplacements non plus : beaucoup sont à cheval sur deux dalles, comme avant sur le quadrillage.

## Ce que le jeu affiche

Le jeu assemble le plateau à partir de quelques dessins par biome et d'une liste de cases par carte (`terrain_board.gd`). Une image par carte aurait pesé environ 150 Mo pour toute la campagne ; les dessins du Gué pèsent 2,6 Mo pour ses vingt missions.

| Dessin | Gué, dans `prototype/assets/decor/gue/` | Rôle |
| --- | --- | --- |
| Fond | `fond_gue.png`, 1280 × 800 | Ciel et brume, plein écran |
| Dessus | `dalles_gue.png`, 900 × 900, se répète | Matière des dalles |
| Paroi | `paroi_gue.png`, 660 × 660, se répète | Côtés qui descendent dans la brume |
| Sculpture | `chouette_gue.png`, 212 × 216 | Posée sur la paroi de gauche |
| Cour | `cour_gue.png`, 246 × 108 | Sous la forteresse et sous la dernière dalle du chemin |
| Cascade | `cascade_gue.png`, 72 × 280 | Carte d'ouverture seulement |
| Cases | `cases_gue.json` | Silhouette de chaque carte |

- Le plateau est peint une fois au double de sa taille, quand la carte change. Ensuite le jeu n'affiche que cette image.
- Une carte absente de la liste prend la silhouette `common`. S'il manque un dessin nécessaire, le biome garde son ancien affichage.
- La rivière, le pont, les chemins, les emplacements, les arbres et les unités restent dessinés par le jeu, par-dessus.
- **Chouette corrigée** (retour du porteur, 28 décembre 2026) : la v0.348 est sortie avec une ancienne chouette, vue de face sur un mur en biais. La version de Codex accordée à la perspective du mur (`85a36915`) est reprise en v0.350.
- Les images du pilote (`sol_gue.png`, `socle_gue.png`), devenues inutiles, sont retirées en v0.348, le porteur informé.
- Sources et méthode de Codex : `design/essais/decors_biomes/gue/`.

## Miniatures

Demande du porteur, 28 décembre 2026 (« Oui, vas-y »). Développées après la v0.348, publiées en v0.350 (« Oui, publie », 28 décembre).

- Les miniatures du menu de campagne et du détail des offres montrent le même plateau en relief qu'en combat, réduit. Elles n'ont pas d'image propre : un nouveau biome en relief aura ses miniatures sans travail en plus.
- Le tracé, les emplacements, les arbres et la forteresse gardent leur dessin de miniature. Le fond sombre du cadre reste, sans le ciel du biome.
- La brume finit au bas du cadre, quelle que soit la taille de la miniature. Le plateau descend de quelques pixels quand un bloc dépasserait en haut.
- Dans les autres biomes, les miniatures n'ont pas changé.

## Lisibilité

- Contraste des textes posés à même le décor, mesuré sur le Gué : 5,8 ou plus en haut de l'écran, mais 2,8 en bas, où la brume est claire. Ces textes ont maintenant un fin contour de la couleur du fond d'origine, invisible sur les biomes non refaits.
- Le sol reste peu contrasté et moins vif que les unités.

## Contrôles

- `test_decor_art.gd` vérifie sur les 181 cartes que chaque pas du chemin est au milieu d'une dalle, sans dalle en trop. Sur les cartes à plateau peint, il vérifie que les dalles du chemin, les emplacements, les arbres, les décors, la cour et la rivière reposent sur un sol à hauteur de route. Cinq défauts introduits exprès, cinq détectés.
- Les dix cartes du Gué regardées en jeu, dans l'une ou l'autre faction, Crue comprise. Seize missions des neuf autres biomes regardées, dont des cartes à deux et trois entrées et des couloirs voisins.
- Vagues 10 avec boss regardées dans les deux factions. Changement de carte dans la même partie : au retour sur une carte, l’image est identique, drapeau animé excepté.
- Miniatures (`test_campaign_miniature_v281.gd`, 18 542 contrôles) : dans les cinq tailles employées, chaque point du chemin et chaque emplacement est au milieu de sa dalle, les décors sont au sol et tout tient dans le cadre. Cinq défauts introduits exprès, cinq détectés. Les miniatures des 171 cartes sans relief sont identiques au pixel près, dans les deux factions.
- Régression complète : voir la section Claude Code de `PASSATION.md`.

## Reste à faire

- Avis du porteur sur la cascade et la cour.
- Plateaux en relief des autres biomes : dessins et listes de cases de Codex.
