# Strates et repères dans les miniatures des mines

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (4cd35b24), à brancher.

![Avant-après à taille de jeu](essais/miniatures_mines_v0275/Miniatures_mines_avant_apres.png)

[Écran complet de la mission 140](essais/miniatures_mines_v0275/Mission_140_ecran_complet.png)

## Dessin essayé

Les missions 121 à 140 reprennent les strates du plateau et trois pièces de décor par carte. Les cristaux distinguent la Grotte aux Cristaux, les traverses et le chariot distinguent les Rails Abandonnés, et le bassin situe le Lac Noir.

Pour `mine`, projeter `DecorArt.overlay("mine")` entre le sol et la chaussée. Employer la méthode du [désert](Visuels_Miniatures_Desert.md), avec l’opacité d’origine. Choisir trois pièces parmi `DecorArt.props()` en privilégiant d’abord la forge, les bassins et les cristaux, puis les chariots et les rails, puis les autres silhouettes. Examiner chaque modèle avant une occurrence supplémentaire. Réutiliser les dégagements des routes, des entrées, des emplacements et de la forteresse testés pour la [nécropole](Visuels_Miniatures_Necropole.md).

Agrandir les pièces de 25 % autour de leur point d’ancrage dans la miniature, puis vérifier leur encombrement à cette taille. Dessiner les pièces après la chaussée et sous les repères. Les rails restent hors de la chaussée. Aucun fichier image d’exécution supplémentaire.

## Contrôles

Vingt captures dans les deux factions couvrent les missions 124, 125, 127 et 140, ainsi que la mission 120 en témoin. Les paires du désert concordent pixel par pixel. Pour les mines, les différences restent dans la miniature, au-dessus de la légende. Les trois placements par carte ont été vérifiés sur les vingt cartes du biome dans les deux factions. Les suites de l’aperçu de campagne, du décor et de l’Éboulement totalisent 42 099 contrôles réussis.
