# Portée de tir sur la route

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275 (49a1f83b). Avis du porteur attendu.

![Comparatif de la portée à taille de jeu](essais/portee_tir_v0275/Portee_avant_apres.png)

[Vue complète sur la carte à trois entrées](essais/portee_tir_v0275/Portee_trois_entrees.png)

## Dessin essayé

Les tronçons couverts ressortent par un trait doré pour l’unité sélectionnée et cyan pour un aperçu. De petites barres transversales indiquent l’entrée et la sortie de la zone de tir sur chaque tronçon. À l’entrée de la carte, le disque de départ reste au premier plan.

Réutiliser les sections existantes de `map_covered_routes()` pour la portée actuelle et l’aperçu. Ignorer toute section de moins de deux points. L’anneau de portée et les liens de synergie conservent leur dessin.

| Élément | Réglage essayé |
| --- | --- |
| Trait longitudinal | Filet sombre #233734 de 7 px, puis trait de 3,5 px en #EFD197 pour la portée actuelle ou #9FDFED pour l’aperçu. |
| Marque transversale | Centrée sur chaque extrémité, perpendiculaire au premier ou dernier segment. Filet de 10 px de long et 4 px d’épaisseur, puis trait coloré de 8 px de long et 2 px d’épaisseur. |

Tracer avec l’anticrénelage. Aucun fichier image supplémentaire n’est requis.

## Contrôles

Douze captures natives couvrent la portée actuelle au Gué, l’aperçu d’achat au Gué et l’aperçu à trois entrées, dans les deux factions. Le rayon, les coordonnées des tronçons, l’emplacement, les défenseurs et l’or concordent avant et après. Les zones proches des extrémités changent dans chaque paire.

630 contrôles ciblés réussis pour la géométrie des routes (36), l’aperçu d’achat (516) et les règles de la Tempête de sable (78). Le dessin a été essayé sur une copie locale. La tempête est couverte par la suite de tests et reste à revoir visuellement lors du branchement.
