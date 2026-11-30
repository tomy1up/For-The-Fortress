# Portée de tir sur la route

Proposition révisée le 30 novembre 2026 à la demande du porteur. Essai sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (6d290cb7), à brancher.

![Avant-après à taille de jeu](essais/portee_tir_ellipse_v0275/Portee_avant_apres.png)

[Zoom ×5 d’une extrémité](essais/portee_tir_ellipse_v0275/Detail_contour.png) · [Vue complète sur la carte à trois entrées](essais/portee_tir_ellipse_v0275/Portee_trois_entrees.png)

## Dessin essayé

Réutiliser le tracé des tronçons de `map_covered_routes()` et le polygone de `range_outline()` avec le même centre et le même rayon. Retirer le point répété qui ferme l’anneau avant les opérations sur les polygones. Le contour externe se termine sur l’ellipse projetée et le trait coloré laisse 1,75 px de bord sombre à l’intérieur de cette courbe.

- Construire des bandes de 7 px pour le filet sombre (#233734) et de 3,5 px pour le trait intérieur (#EFD197 pour la portée actuelle, #9FDFED pour l’aperçu). La maquette emploie `Geometry2D.offset_polyline()` avec jointures en onglet et bouts droits.
- Si l’extrémité correspond au rayon à 0,01 case près après inversion de la projection, prolonger temporairement les deux axes du tracé dans la direction du segment. Le découpage les arrête sur l’ellipse même si la route la traverse de biais. La longueur d’essai est `2 × rayon × AXIS.length() + 7 px`.
- Intersecter la bande sombre avec le polygone de l’anneau. Intersecter la bande colorée avec ce même polygone rentré de 1,75 px. Des polygones remplis et un filet anticrénelé de 1 px de la même couleur composent chaque bande.
- Si une entrée ou une sortie de carte se trouve à l’intérieur de l’anneau, prolonger seulement le filet sombre de 1,75 px pour refermer le bout droit. Le repère de carte reste dessiné comme avant.

Aucune texture supplémentaire. Ignorer les sections de moins de deux points. L’affichage de la portée en production relève du branchement par Claude Code. Mutualiser le calcul de l’ellipse et de son retrait pour les tronçons d’un même rayon.

## Contrôles

Douze captures natives dans les deux factions, pour la portée actuelle au Gué, l’aperçu d’achat au Gué et celui de la carte à trois entrées. Les rayons et les coordonnées des tronçons concordent avant et après. Les quatorze intersections distinctes et le zoom ×5 ont été vérifiés.

630 contrôles ciblés réussis pour la géométrie des routes (36), l’aperçu d’achat (516) et les règles de la Tempête de sable (78). Le rendu pendant la tempête a été contrôlé sur les missions 111 et 120. [Captures et cas de tangence](Visuels_Portee_Tir_Tempete.md).
