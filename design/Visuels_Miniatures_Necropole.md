# Décor dans les miniatures de la nécropole

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (2a360986), à brancher.

![Avant-après à taille de jeu](essais/miniatures_necropole_v0275/Miniatures_necropole_avant_apres.png)

[Écran complet des Tombes Jumelles](essais/miniatures_necropole_v0275/Mission_197_ecran_complet.png)

## Dessin essayé

Trois éléments du décor de combat donnent des repères propres à chaque carte. Les arches et les mausolées restent les formes les plus lisibles. Les arbres morts, les stèles et les ossements sont plus discrets à cette échelle.

Pour les cartes `necro`, lire les placements et les textures existantes de `DecorArt.props()`. Projeter l’ancre de jeu avec la géométrie de la miniature. Convertir la taille et les déports du rectangle source par le rapport entre la projection du plateau et celle de la miniature. Arrondir le rectangle au pixel, réduire les textures par Lanczos et partager la petite texture entre les pièces de même modèle et taille.

Retenir les trois premières pièces qui tiennent. Garder l’ancre si possible. Sinon, essayer ces déports en pixels dans l’ordre (0, 4), (−5, 0), (5, 0), (0, −4), (−5, 4), (5, 4) et (0, 7). Le pied reste sur la surface du terrain. Réserver 4 px autour du centre de la route, 6 px autour des entrées, le rectangle des emplacements et 2 px autour de la forteresse. Laisser 1 px entre pièces. Dessiner après la chaussée et avant les repères.

## Contrôles

Sur chacune des vingt missions 181 à 200, les deux factions ont trouvé trois placements. Vingt captures couvrent les missions 181, 185, 197 et 200 ainsi que la mission 154 en témoin. Les paires du témoin concordent pixel par pixel. Les différences des quatre autres cartes sont limitées à la miniature. L’aperçu, les états de campagne et les contrôles du décor passent avec 40 203 contrôles ciblés réussis.
