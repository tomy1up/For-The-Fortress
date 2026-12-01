# Entrée de l’ennemi survolé

Maquette du 30 novembre 2026 sur copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (6a99724e), à brancher.

Quand on inspecte un ennemi sur une carte à plusieurs entrées, son étiquette d’entrée prend la même couleur que la mention « Vient de l’entrée » dans la fiche. Un anneau rappelle où la route commence. Le chevron doré identifie toujours l’ennemi.

![Avant-après en combat, à taille de jeu](essais/entree_ennemi_v0275/Entree_ennemi_avant_apres.png)

[Écran complet de l’atelier à trois entrées](essais/entree_ennemi_v0275/Entree_3_ecran_complet.png)

## Réglages pour le branchement

En combat seulement, trouver la route dont l’identifiant correspond au `route_id` de l’ennemi vivant désigné par `inspected_enemy_id`. Sur les cartes à plusieurs routes, remplir son étiquette existante avec `entry_color(index)` et dessiner son titre en `#10271F`. Au premier point projeté de la route, tracer un anneau de rayon 9 px, d’abord en `#152722` sur 4 px puis en couleur d’entrée sur 2 px. L’anneau passe derrière les acteurs. Garder les couleurs ordinaires des autres entrées et les états de survol de la prévision de vague.

## Vérifications

Vingt captures avant et après dans les deux factions. Contrôles sur une carte à deux entrées, une carte à trois entrées avec un ennemi de test sur la troisième, une carte à entrée unique, la préparation avec prévision survolée et le combat sans ennemi inspecté. Les captures vérifient que seule l’étiquette correspondant à la fiche change et que la fiche reste identique. Les trois suites ciblées totalisent 1 955 contrôles réussis. Branchement à faire par Claude Code.
