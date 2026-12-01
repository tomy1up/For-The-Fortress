# Cendres et décor dans les miniatures volcaniques

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (7d1b55d6), à brancher.

![Avant-après des miniatures à taille de jeu](essais/miniatures_volcan_v0275/Miniatures_volcan_avant_apres.png)

[Écran complet du Cœur en Éruption](essais/miniatures_volcan_v0275/Mission_80_ecran_complet.png)

## Dessin essayé

Les miniatures du décor `volcanic` reprennent les cendres du sol et trois pièces choisies parmi les décors de combat. Les fissures des dalles de lave figée gardent leur teinte brique sombre. Les fumerolles et le basalte se détachent de la chaussée claire.

- Dessiner `DecorArt.overlay("volcanic")` entre le sol et la chaussée. Employer la projection et le recadrage du [littoral](Visuels_Miniatures_Littoral.md), avec l’opacité d’origine du calque de cendres.
- Choisir trois pièces via `DecorArt.props()`, en privilégiant la variété avec un premier passage par type. À occurrence égale, essayer la lave figée, la fumerolle, puis les autres types dans l’ordre du décor. Réutiliser la réduction, les petits déports et les dégagements des routes et repères décrits pour la [nécropole](Visuels_Miniatures_Necropole.md). Dessiner les pièces après la chaussée, sous les marqueurs.
- Les éruptions en combat gardent leurs alertes, leurs emplacements et leurs règles.

Aucun fichier image d’exécution supplémentaire.

## Contrôles

Vingt captures sur les missions 61, 66, 71, 80 et la mission 174 en témoin, dans les deux factions. Les deux paires de la mission 174 concordent pixel par pixel. Les différences des cartes volcaniques restent dans la miniature et les données de campagne concordent. Trois placements ont été vérifiés sur chacune des vingt cartes volcaniques dans les deux factions. Les suites de l’aperçu de campagne, du décor et des éruptions passent avec 40 260 contrôles réussis.
