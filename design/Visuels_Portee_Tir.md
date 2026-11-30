# Portée de tir sur la route

Proposition révisée le 30 novembre 2026 à la demande du porteur. Essai sur une copie de la v0.275 (49a1f83b). Avis du porteur attendu.

![Marques précédentes et marques alignées sur l’anneau à taille de jeu](essais/portee_tir_anneau_v0275/Portee_avant_apres.png)

[Vue complète sur la carte à trois entrées](essais/portee_tir_anneau_v0275/Portee_trois_entrees.png)

## Dessin essayé

Le trait doré indique les tronçons couverts par le défenseur sélectionné. Le trait cyan indique ceux couverts dans l’aperçu. Aux intersections, un court arc de la même couleur souligne l’anneau de portée. Une entrée ou une sortie de carte située à l’intérieur conserve son repère habituel.

Réutiliser les sections existantes de `map_covered_routes()` et leur appliquer le même centre et le même rayon que l’anneau correspondant. L’anneau, les liens de synergie et les distances de tir conservent leurs calculs.

| Élément | Réglage essayé |
| --- | --- |
| Trait longitudinal | Filet sombre #233734 de 7 px, puis trait de 3,5 px en #EFD197 pour la portée actuelle ou #9FDFED pour l’aperçu. Ignorer les sections de moins de deux points. |
| Intersection | Pour chaque extrémité, inverser la projection isométrique par rapport au centre. Dessiner le repère si la distance au centre correspond au rayon à 0,01 case près. |
| Arc | Calculer l’angle au point d’intersection dans le plan du plateau. Échantillonner neuf points de part et d’autre de cet angle sur le cercle de portée. Diviser 5,5 px par la longueur du vecteur tangent projeté pour le demi-angle. Projeter les points comme pour l’anneau. Filet sombre de 4 px puis trait coloré de 2 px. |

Tracer avec l’anticrénelage. Aucun fichier image supplémentaire n’est requis.

## Contrôles

Douze captures natives couvrent la portée actuelle au Gué, l’aperçu d’achat au Gué et celui de la carte à trois entrées dans les deux factions. Le rayon, le centre, les coordonnées des tronçons, les défenseurs et l’or concordent avant et après. Quatorze intersections distinctes ont été vérifiées dans les six paires, ainsi que deux entrées de carte à l’intérieur du rayon.

630 contrôles ciblés réussis pour la géométrie des routes (36), l’aperçu d’achat (516) et les règles de la Tempête de sable (78). Le rendu pendant la tempête reste à vérifier visuellement lors du branchement.
