# Rivière et pont dans la miniature de la Vallée du Gué

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (7d089fe2), à brancher.

![Avant-après à taille de jeu dans les deux factions](essais/miniature_gue_v0275/Miniature_gue_avant_apres.png)

[Écran complet de la première mission](essais/miniature_gue_v0275/Mission_1_ecran_complet.png)

## Dessin essayé

La miniature de la mission 1 réutilise la rivière et le pont du plateau. La rivière traverse la carte sous la chaussée et le tablier du pont marque l’endroit où les ennemis la franchissent.

Dans `CampaignScreen.TerrainPreview`, pour `valley_ford`, obtenir les calques existants via `DecorArt.ford_overlay()` avec les clés `riviere_du_gue` et `pont_du_gue`. La position et la taille du rectangle source sont exprimées dans la projection du plateau. L’échelle de conversion vaut la différence horizontale entre les deux premiers sommets du terrain de la miniature, divisée par la largeur du terrain en cases et par 27. Soustraire l’origine du plateau (658, 174) à la position source, multiplier par cette échelle et ajouter le premier sommet de la miniature. Appliquer la même échelle à la taille du rectangle.

Dessiner la rivière après le sol et avant la chaussée. Dessiner le pont après la chaussée et avant les emplacements de défense et les repères d’entrée et de forteresse. Utiliser le filtrage linéaire. Aucun nouveau fichier image d’exécution n’est nécessaire.

## Contrôles

Seize captures de l’écran de campagne, dans les deux factions. Les différences de la mission 1 sont limitées à la rivière et au pont. Les missions 2, 21 et 51 servent de témoins et leurs paires de captures sont identiques, y compris la miniature des tronçons inondés du marais déjà approuvée. Les données de progression, les routes et les emplacements sont identiques avant et après.

Les suites ciblées passent avec 854 contrôles de l’aperçu de campagne, 156 des états de campagne et 39 193 du décor. Le premier passage de la suite décor dans la copie isolée a signalé l’absence des trois fichiers de référence des bassins. Le passage après copie des références du dépôt réussit.
