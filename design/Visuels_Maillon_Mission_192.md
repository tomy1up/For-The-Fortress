# Repli du maillon de synergie en mission 192

Maquette contrôlée sur la v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Maillon de synergie à taille de jeu avec l’archer puis le mage](essais/maillon_192_v0296/Maillon_mission_192.png)

[Voir le plateau complet](essais/maillon_192_v0296/Plateau_192.png)

En mission 192, l’Archer elfe ou le Mage humain en case 3 masque le maillon de la case 6. Le déplacement supplémentaire de 52 px à gauche fait ressortir le maillon au bord de la route. Le trait indique la case et reste dans la couche au sol, sous les unités et les volumes du plateau.

## Pour l’intégration

- Essayer le décalage `Vector2(-52, 0)` seulement lorsqu’un repère est resté au centre faute de place admissible après les vingt essais existants. Garder les contrôles de bord du plateau, de silhouettes, des autres cases et des maillons déjà placés. Sur cette place de repli, les 6 px du trait près du maillon sont dégagés.
- Les rectangles de repos et le contour de forteresse du jeu servent de référence pour ce relevé. Sur la v0.296, les cas en mission 69 précédemment relevés ont une place selon ces mesures. Le test de référence retrouve 76 contours sans point visible. Le relevé artistique précédent en comptait 97 avec sa propre approximation.

## Contrôles de l’atelier

13 248 maillons sur 200 missions, les deux factions, les six cases et les trois défenseurs de base par faction. Les seules différences sont les deux cas signalés côté Alliance en mission 192. Dix captures natives dont des témoins des missions 2 et 69. Les différences d’image se limitent à la zone du maillon et de son trait. Deux suites ciblées réussies, 60 350 contrôles Godot.
