# Paysages du Gué dans les miniatures de campagne

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (7b2af900), à brancher.

![Avant-après à taille de jeu](essais/miniatures_decors_gue_v0275/Miniatures_gue_decors_avant_apres.png)

[Écran complet de la Vallée du Gué](essais/miniatures_decors_gue_v0275/Mission_1_ecran_complet.png)

## Dessin essayé

Pour les missions 1 à 20, reprendre quatre pièces parmi les arbres fixes, les rochers et les petits végétaux du plateau. Le pont et la rivière de la première carte gardent leur calage.

Pour les cartes de `DecorArt.ford_map()`, prendre les arbres de `definition.trees` avec `DecorArt.ford_tree()`, puis le décor de `scenery_for()` avec `DecorArt.ford_prop()`. Garder la taille de chaque pièce et son miroir, puis appliquer un facteur supplémentaire de 0,88 aux pins et de 1,30 aux rochers et petits végétaux. Essayer un pin en premier et examiner chaque famille avant une occurrence supplémentaire. Retenir les quatre premiers placements valides avec les marges et les déports documentés pour la [nécropole](Visuels_Miniatures_Necropole.md). Dessiner après la chaussée et le pont, puis poser les emplacements et les repères. Aucun nouveau fichier image d’exécution.

## Contrôles

Vingt captures couvrent les missions 1, 2, 7 et 20, avec la mission 21 en témoin, dans les deux factions. Les deux paires du témoin concordent pixel par pixel. Les différences des cartes du Gué restent dans la miniature, au-dessus de la légende. Quatre placements ont été trouvés sur chacune des dix cartes du Gué réutilisées par les vingt missions, dans les deux factions. Les suites de l’aperçu, du décor de terrain et des ressources de décor totalisent 44 395 contrôles réussis.
