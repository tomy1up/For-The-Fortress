# Signal de perte de PV de la forteresse

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (269307c9), à brancher.

![Signal de perte de PV avant et après](essais/signal_breche_v0275/Signal_breche_avant_apres.png)

[Comparaison sur le plateau entier à trois entrées](essais/signal_breche_v0275/Signal_breche_trois_entrees.png)

## Dessin

Le cartouche affiche les PV effectivement perdus et le nombre d’ennemis passés. L’écu fendu marque la perte de PV. La pointe désigne la forteresse et le contour qui entourait le bâtiment est retiré pour dégager la silhouette et la réaction du roi.

Le dessin d’essai est placé dans `_draw_breach_feedback()`. Réutiliser `breach_text` et la durée actuelle de 2,5 secondes réelles. Utiliser l’état des PV de la forteresse après le passage pour choisir les couleurs.

| Élément | Réglage essayé |
| --- | --- |
| Cartouche | Hauteur 30 px, largeur du texte en corps 15 arrondie au pixel supérieur puis augmentée de 48 px. Rayon 6 px, bordure 1 px. |
| Position | Centré au-dessus de la forteresse, à 36 px au-dessus du haut de son rectangle. Bord gauche entre 330 px et 1256 px moins la largeur du cartouche. |
| Pointe | Centrée sur la forteresse avec une marge latérale minimale de 12 px. Triangle de 12 × 6 px dans la couleur du bord, creusé par un triangle de 8 × 4 px dans la couleur du fond. Dessin derrière le cartouche, base à 1 px au-dessus de sa bordure basse. |
| Couleurs | Bord et écu #DDA18F sur fond #28241F, ou #ED8B77 sur fond #34201F en cas de défaite. Texte #F6DBCD aux coordonnées (36, 21) depuis le coin supérieur gauche. |
| Écu | Centré en (15, 15) dans le cartouche. Silhouette passant par (−7, −7), (7, −7), (7, 2), (0, 8) et (−7, 2) autour de ce centre. Fissure de 1,75 px dans la couleur du fond aux points (2, −6), (−2, −1), (1, 0) et (−1, 5). |
| Séparateur | Ligne de 1 px à x = 28, de y = 6 à 24, couleur de bord à 32 % d’opacité. |

## Contrôles

Douze captures à taille native sur six situations comparées, dont une arrivée simple et une double arrivée fatale dans chaque faction, ainsi que des cartes à deux et trois entrées. Pour les doubles arrivées, la forteresse a été placée à 3 PV avant de lancer les deux attaquants. Le moteur a enregistré une perte effective de 3 PV et la défaite dans les deux versions. Les données du signal, l’état du combat et le rendu du roi et de la forteresse ont été comparés avant et après.

538 contrôles ciblés réussis dans les suites du signal de brèche (41), de l’état de la forteresse (59) et du roi (438). La suite du signal couvre les vitesses ×1 et ×2. Les modifications d’affichage ont été essayées sur une copie locale.
