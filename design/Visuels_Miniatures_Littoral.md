# Mer et falaises dans les miniatures du littoral

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (f052440c), à brancher.

![Avant-après à taille de jeu](essais/miniatures_littoral_v0275/Miniatures_littoral_avant_apres.png)

[Écran complet du Cimetière des Navires](essais/miniatures_littoral_v0275/Mission_174_ecran_complet.png)

## Dessin essayé

Réutiliser le calque des falaises et de l’écume du plateau pour les cartes `coast`, via `DecorArt.overlay("coast")`. Dessiner après le sol et avant la chaussée. Les routes, emplacements, numéros d’entrée et forteresses gardent le premier plan.

Employer la même conversion que pour la rivière du Gué. Calculer l’échelle à partir de l’arête du losange, de la largeur du terrain en cases et de la projection du plateau (27 px). Soustraire à la position du calque l’origine du plateau (658, 174), appliquer l’échelle et ajouter le premier sommet du terrain. Arrondir la position et la taille au pixel, réduire la texture avec Lanczos et recadrer au rectangle intérieur de la miniature (3 px sur les côtés et en haut, 20 px réservés en bas). Appliquer aux huit premières lignes du calque recadré un fondu d’opacité progressif de 0 à 100 % pour fondre la mer dans le fond. La petite texture peut être conservée en mémoire et partagée entre les cartes. Aucun nouveau fichier image d’exécution.

## Contrôles

Vingt captures des missions 161, 167, 174 et 180 et de la mission 154 en témoin, dans les deux factions. Les deux paires de la mission 154 concordent pixel par pixel. Les différences sur les quatre cartes du littoral restent dans la miniature, au-dessus de sa légende. La projection du calque a aussi été vérifiée sur les vingt cartes du biome. Les états de progression, les tracés et les repères concordent entre les deux versions.

Les suites ciblées totalisent 45 967 contrôles réussis (aperçu de campagne, décor et chapitre 17).
