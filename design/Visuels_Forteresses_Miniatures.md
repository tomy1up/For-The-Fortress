# Forteresses par faction dans les miniatures de campagne

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (cf3b540c), à brancher.

![Avant-après des forteresses à taille de jeu](essais/miniatures_forteresses_v0275/Miniatures_forteresses_avant_apres.png)

[Écran de campagne du Pont-levis](essais/miniatures_forteresses_v0275/Mission_82_ecran_complet.png)

## Dessin essayé

Afficher le bâtiment de la faction jouée. Un point au bout du chemin et un filet court relient la fin du trajet à la silhouette. Même au Pont-levis, où le décor représente la citadelle adverse, la forteresse à défendre reprend les couleurs de la faction jouée.

Dans `CampaignScreen.TerrainPreview`, préparer une petite texture par faction à partir de la région `FortressArt.SOURCES` dans `FortressArt.BUILDINGS`. Réduire une seule fois à 24 px de large en gardant les proportions et arrondir la hauteur au pixel supérieur ou inférieur le plus proche (23 px pour l’Alliance et 22 px pour la Horde). La maquette utilise le filtre Lanczos pour la réduction et le filtrage linéaire à l’affichage.

Afficher la texture au point d’arrivée du tracé, décalée de (4, 0) px pour son coin supérieur gauche. Relier l’arrivée au point (9, 10) px relatif à celle-ci avec un trait de 3 px #132621 et un trait intérieur de 1,2 px (#B8D7E8 pour l’Alliance ou #ECC8A0 pour la Horde). Marquer l’arrivée par un point de rayon 3 px en couleur sombre et 2 px dans la couleur du lien. Dessiner le bâtiment après le filet. Aucun nouveau fichier d’image n’est requis.

## Contrôles

Seize captures sur les missions 1, 58, 82 et 197 avant-après et dans les deux factions. Les positions des emplacements, les données de progression, les couleurs de la citadelle et les miniatures approuvées du Gué et du marais concordent. La géométrie des 400 placements (200 cartes et deux factions) a été vérifiée pour garder le bâtiment et le filet à l’écart des emplacements et le bâtiment dans la zone utile. Les suites de l’aperçu de campagne, des états de campagne et des forteresses totalisent 1 448 contrôles réussis.
