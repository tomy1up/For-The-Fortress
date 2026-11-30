# Repères des emplacements de défense

Proposition du 30 novembre 2026, essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (c1b12a47), à brancher.

![Numéros et sélection, avant-après à taille de jeu](essais/reperes_emplacements_v0275/Emplacements_avant_apres.png)

[Vue complète de l’aperçu d’achat sur la carte à trois entrées](essais/reperes_emplacements_v0275/Emplacements_trois_entrees.png)

## Dessin essayé

Après le losange actuel, accentuer ses deux pointes latérales pour l’emplacement sélectionné. Centrer le numéro E1 à E6 avec la largeur réelle du texte. Il reste dans le losange si l’emplacement est libre et descend dans un petit cartouche sous le défenseur, y compris dans l’aperçu d’achat.

| Élément | Réglage essayé |
| --- | --- |
| Pointes du losange sélectionné | Aux pointes x = ±26 depuis le centre. Chaque trait suit la pente du losange sur 9 px vers l’intérieur et 4,5 px de part et d’autre en y. Filet sombre #132625 de 5,5 px puis trait doré #F4D28C de 2,75 px. |
| Numéro | Corps 13. Texte #FFE5A8 si sélectionné, couleur habituelle sinon. Ligne de base à y = 5 si libre et y = 27 avec défenseur ou aperçu. |
| Cartouche | Centré, bord supérieur à y = 14, hauteur 18 px, largeur du texte arrondie au pixel supérieur + 10 px. Fond #132625, coins de 4 px, bord 1 px doré #F4D28C si sélectionné et vert-gris #83A796 sinon. |

Le dessin utilise la boucle des emplacements de `valley_view.gd` et reprend l’état qui décide déjà de décaler le numéro sous un défenseur ou un aperçu. Aucun fichier image supplémentaire n’est requis.

## Contrôles

Seize captures à taille native, avec une sélection occupée, une sélection libre et deux aperçus d’achat, dans les deux factions. Le quatrième cas utilise la carte de l’atelier à trois entrées. Le numéro sélectionné, l’or, les défenseurs, la présence de l’aperçu et la position des emplacements concordent entre les paires. Les phases de repos des unités pouvaient différer entre deux captures. Hors de ces zones animées, les écarts sont localisés aux repères.

Les trois suites ciblées totalisent 770 contrôles réussis. Elles couvrent les raccourcis d’emplacement (68), les aperçus d’achat (516) et la silhouette d’aperçu (186). Le rendu a été essayé sur une copie locale.
