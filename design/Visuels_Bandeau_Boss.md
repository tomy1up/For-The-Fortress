# Bandeau du boss

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le cœur accompagne les PV du boss. La tour marque la perte de PV pour la forteresse si le boss passe. Un badge « Défaite » s’affiche seulement si cette perte est fatale.

![Comparatif du bandeau du boss à taille de jeu](essais/bandeau_boss_v0295/Boss_comparatif.png)

[Voir le bandeau en Héroïque sur la mission 197](essais/bandeau_boss_v0295/Boss_Horde.png)

## Pour l’intégration

- Dans `_update_boss_status`, reprendre les valeurs de `_enemy_health_value` et les icônes `pv_16.png` et `forteresse_16.png`. Aligner les PV à droite à x = 448 avec le cœur juste à gauche. Garder la jauge et le portrait à leurs positions actuelles.
- Placer la tour à (51, 49) dans le bandeau et commencer le texte à x = 73. Réutiliser la perte affichée par la simulation. Le badge « Défaite » occupe 77 × 20 px en (371, 46), dans le cas où `fortress_damage >= fortress_hp`. Garder le fond actuel de l’alerte fatale.
- Conserver les règles de visibilité et l’absence de conflits avec le bandeau d’affixe et les interactions du plateau.

## Contrôles

Quatre scénarios de combat dans les deux factions, en Normal et en Héroïque. Huit captures. Le cas fatal, la survie, l’affichage des PV et la disparition du panneau à la mort du boss sont vérifiés. Les différences de pixels restent dans le bandeau. Les tests de référence du boss et de l’annonce de vague passent 250 contrôles. Maquette sans modification du jeu.
