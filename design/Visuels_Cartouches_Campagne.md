# Cartouches des emplacements voisins

Contrôle du 1er décembre 2026, sur copie de la v0.282. La seconde passe de dessin des cartouches est approuvée pour le prototype. Décalage en double occupation. Validé pour le prototype le 1er décembre 2026 (165aff49), à brancher.

![Comparatif de quatre missions, une puis deux unités](essais/cartouches_campagne_v0282/Cartouches_campagne.png)

## Relevé des 200 missions

Sur les 200 missions, 40 présentent une intersection géométrique entre un cartouche occupé et un losange voisin. Avec l’ordre de dessin v0.282, le losange est dessiné par-dessus le cartouche dans 20 de ces missions. Aucun des 3 000 couples de cartouches occupés ne se chevauche. Le relevé porte sur la géométrie des repères, sans mesurer la silhouette de chaque défenseur.

## Les deux cases sont occupées

Dans les cas capturés, l’unité du bas masque le cartouche de l’unité du haut, même si les deux rectangles de texte sont séparés. En préparation, le prototype sort ce cartouche sur le côté opposé au voisin et ajoute un trait fin qui le rattache à l’emplacement. Il conserve la deuxième passe de dessin et les zones cliquables.

Le décalage essayé est de 39 px sur l’axe horizontal. Il s’applique si les deux cases sont occupées ou prévisualisées, si le voisin est 28 à 48 px plus bas et si l’écart horizontal est de 23 px au plus. Dans les quatre missions testées, le décalage s’effectue à gauche. Le trait bicolore relie le bord intérieur du cartouche à un point à 4 px du centre de la case, côté décalé, à 9 px sous le centre.

## Vérification

32 captures en préparation sur les missions 2, 74, 82 et 121, à un et deux défenseurs dans les deux factions. Vérification du cartouche supérieur et de l’absence de changement dans le recadrage du cartouche inférieur. Les 973 contrôles ciblés passent. Le relevé géométrique et l’essai sur les quatre emplacements ne constituent pas une revue des silhouettes sur l’ensemble de la campagne.

Vérification complémentaire dans les deux sens et avec six défenseurs dans la [fiche des armées complètes](Visuels_Cartouches_Armees.md).
