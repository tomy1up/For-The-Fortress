# Fiches de l’écran Rencontres

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le cœur indique les PV d’un ennemi, la tour la perte de PV pour la forteresse si l’ennemi passe, et la pastille « × » l’effectif prévu. Sur une vague filtrée, le numéro de vague reste en tête et la fiche affiche l’effectif de cette vague.

![Fiches de la mission 1](essais/rencontres_v0294/Rencontres_proposition.png)

[Voir l’écran actuel](essais/rencontres_v0294/Rencontres_avant.png) · [Voir la vague 8 de la mission 97](essais/rencontres_v0294/Rencontres_vague.png) · [Voir la dernière fiche de la mission 197 en Héroïque](essais/rencontres_v0294/Rencontres_heroique_bas.png)

## Pour l’intégration

- Dans `mission_scout.gd`, construire les cartes d’après le nombre d’identités renvoyées par `encounter_data`, en gardant trois colonnes. À l’ouverture et à chaque changement de filtre, calculer la hauteur depuis le nombre de fiches visibles. La fenêtre d’essai garde un affichage de 450 px de haut et défile dès la quatrième rangée. Revenir en haut quand le filtre change.
- La maquette place les cartes de 356 × 140 px tous les 384 px horizontalement et 152 px verticalement. Le cadre de défilement mesure 1140 × 450 px à partir de (24, 106) dans le panneau. Le portrait, l’origine et le nom restent à leur place.
- Reprendre `pv_16.png` et `forteresse_16.png` à partir de (110, 60), espacés de 118 px. Les chiffres commencent 21 px après l’icône. Placer l’effectif en bas à y = 97, suivi des vagues d’apparition pour la vue complète. Garder les effectifs par vague au survol, les chiffres du modèle et les décimales du jeu.

## Contrôles et limite observée

200 missions, deux factions et deux difficultés jouables, soit 8 800 vues complètes ou filtrées et 146 420 contrôles individuels dans la maquette. La grille actuelle s’arrête à neuf fiches dans 94 vues. La dixième fiche peut être celle du boss, par exemple le Maréchal de l’Alliance en mission 197 Héroïque côté Horde. La maquette permet de la retrouver à la molette. Passer de cette vue à une vague remet la liste en haut et garde le focus sur le filtre. Les 6 153 contrôles de référence des Rencontres passent sur la v0.294. La maquette ne modifie aucun fichier du jeu. [Mesures](essais/rencontres_v0294/Mesures.json)
