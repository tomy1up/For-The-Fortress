# Portée de tir sur la route

Proposition révisée le 30 novembre 2026 à la demande du porteur. Essai sur une copie de la v0.275 (49a1f83b). Avis du porteur attendu.

![Avant-après à taille de jeu](essais/portee_tir_contour_v0275/Portee_avant_apres.png)

[Vue complète sur la carte à trois entrées](essais/portee_tir_contour_v0275/Portee_trois_entrees.png)

## Dessin essayé

Dessiner les tronçons déjà renvoyés par `map_covered_routes()` avec deux polylignes anticrénelées superposées. Utiliser d’abord un trait sombre #233734 de 7 px, puis un trait de 3,5 px. Le trait supérieur est doré (#EFD197) pour la portée actuelle et cyan (#9FDFED) pour l’aperçu. Les deux traits s’arrêtent à l’extrémité des sections. Ignorer les sections de moins de deux points. Cela remplace les marques des deux essais précédents. Aucun fichier image supplémentaire n’est requis.

## Contrôles

Douze captures natives dans les deux factions, pour la portée actuelle au Gué, l’aperçu d’achat au Gué et celui de la carte à trois entrées. Les sections et leur rayon concordent avant et après, et le milieu des segments testés conserve le même rendu. Les quatorze intersections vérifiées montrent la suppression des marques.

630 contrôles ciblés réussis pour la géométrie des routes (36), l’aperçu d’achat (516) et les règles de la Tempête de sable (78). Le rendu pendant la tempête reste à vérifier visuellement lors du branchement.
