# Arrivées par entrée dans le bilan

Maquette contrôlée sur la v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Totaux par entrée dans le bilan essentiel et dans le détail d’une vague](essais/arrivees_bilan_v0296/Arrivees_par_entree.png)

[Voir le bilan de vague à taille de jeu](essais/arrivees_bilan_v0296/Bilan_vague_Horde.png)

Les pastilles numérotées reprennent les couleurs du plateau. À côté du numéro figure le nombre d’ennemis arrivés par l’entrée correspondante, y compris si ce nombre vaut zéro. Dans « Essentiel », ce sont les totaux de la partie. Dans « Vagues », la ligne « À la forteresse » ne couvre que la vague sélectionnée.

## Pour l’intégration

- Afficher les pastilles dans l’ordre de `model.routes`. Dans « Essentiel », lire `arrivals_by_route` de la partie. Dans « Vagues », lire le relevé de la vague sélectionnée. Le total inclut les attaquants qui ont atteint la forteresse même si une protection a annulé leurs dégâts.
- Reprendre `entry_color`, une pastille de 60 × 19 px au pas de 66 px, un numéro d’entrée et un effectif distincts. Le numéro identifie l’entrée indépendamment de la couleur.
- Conserver la ligne vide pour la défense finale, les cartes à une seule entrée et les relevés sans détail par route. Conserver les données de rapport. Le repère par entrée est consultatif.

## Contrôles de l’atelier

Six simulations dans les deux factions, sur des cartes à une, deux et trois entrées. Les premières vagues à plusieurs entrées utilisent un calendrier de contrôle pour rendre visibles des zéros et des effectifs différents. Le moteur produit les relevés. Les 36 captures contrôlent les deux onglets et le retour à la défense finale. Le rapport reste identique avant et après le rendu. Deux suites ciblées réussies, 356 contrôles Godot et 17 tests Python.
