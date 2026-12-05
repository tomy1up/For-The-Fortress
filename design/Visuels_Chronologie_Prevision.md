# Chronologie des groupes dans la prévision de vague

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Prévisions à cinq groupes en Héroïque et à vitesse ×2](essais/chronologie_prevision_v0295/Arrivees_avant_apres.png)

[Voir la prévision en jeu sur Les Tombes jumelles](essais/chronologie_prevision_v0295/Arrivees_taille_native.png)

Chaque groupe se place sur la même échelle de temps. Le trait coloré va de la première à la dernière apparition du groupe. Un point suffit quand les deux horaires sont identiques. Les horaires exacts restent dans l’infobulle. L’échelle affiche le temps relatif au départ de la vague à la vitesse sélectionnée.

## Pour l’intégration

Afficher la chronologie si au moins deux groupes sont visibles. Lire `first_at` et `last_at` pour chaque groupe. Prendre le plus grand `last_at`, arrondir au multiple de 5 s supérieur et utiliser au minimum 5 s. Projeter toutes les positions sur cette échelle en secondes de combat. Pour le libellé de l’échelle, diviser cette borne par la vitesse et utiliser le format numérique de la prévision. Basculer de ×1 à ×2 met à jour le libellé et conserve la position relative des groupes.

Dans chaque ligne, placer un fond de 229 × 2 px à x = 51 et au bas du groupe. Tracer les intervalles en 4 px et les apparitions instantanées en 4 × 4 px. Reprendre la couleur du groupe, éclaircie vers `#F0DEAA`. Les barres et l’échelle laissent passer la souris. Conserver les puces d’entrée, leurs zones de survol, les cartes de groupe et la hauteur du panneau. L’échelle prend place sous le titre, alignée à droite dans la même zone que les barres.

## Contrôles

Vingt captures à taille de jeu dans les deux factions sur les missions 1, 124 et 197, pour un groupe, quatre groupes à ×1 puis ×2, deux groupes à trois entrées et cinq groupes en Héroïque. Les 30 intervalles dessinés ont été vérifiés dans la maquette. La capture à groupe unique reste identique par paire. Les différences se limitent à la prévision, dont les données, horaires, infobulles et dimensions concordent avant et après. Les trois suites ciblées de référence totalisent 2 099 contrôles réussis. L’intégration et ses tests restent à faire après validation.
