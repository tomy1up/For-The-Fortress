# Prototype v0.348 — Le Gué prend du relief

**Missions 1 à 20 : des plateaux en relief**
- Le plateau du Gué devient un bloc de falaises couvertes de lierre, au-dessus de la brume, avec une chouette de pierre sculptée dans la paroi.
- Chacune des dix cartes a sa propre silhouette : avancées, failles, corniches et blocs isolés.
- Sur la carte des missions 1 et 11, la rivière tombe en cascade au bord du plateau.
- La forteresse est posée sur une cour dallée.

**Dans tous les biomes : les chemins suivent les dalles**
- Le chemin des attaquants est posé dalle par dalle, et les ennemis marchent au milieu des dalles.
- Deux chemins côte à côte gardent un trait sombre entre eux.

**Aucune règle ni valeur de jeu ne change** : mêmes tracés, mêmes portées, mêmes emplacements.

Demande du porteur, 27 décembre 2026, inspirée des cartes de *Dofus*. Le décor du Gué est adopté (« hormis cela, c'est bon pour moi »), avec la concordance des dalles et des chemins pour tous les biomes. Dessins de Codex, assemblage par Claude Code. Fiche : `design/Decors_biomes.md`.

## Contrôles

- **Régression complète** : 218 suites sur 218, 2 266 494 contrôles Godot, 22 tests Python.
- **Dalles et chemins** : vérifiés sur les 181 cartes de la campagne. Cinq défauts introduits exprès, cinq détectés.
- **Régression visuelle** : 265 écrans comparés. Les 12 menus sont identiques. Les 253 vues de plateau changent, comme prévu ; sur les 138 qui montrent un plateau plat, seul le chemin a changé, à un ou deux pixels près sur trois d'entre elles. Références renouvelées après contrôle.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 291 sources conformes au projet. Sur 22 écrans comparés, le jeu exporté est identique aux sources.
- **Regardé en jeu** : les dix cartes du Gué, la Crue, la vague 10 avec boss dans les deux factions, le changement de carte, et seize missions des neuf autres biomes.

## Limites

- Les autres biomes gardent leur plateau plat, en attendant les dessins de Codex.
- Les miniatures du menu de campagne montrent encore l'ancien plateau du Gué.
- La cascade, la cour dallée et les teintes du chemin hors du Gué sont un habillage de prototype à confirmer.
