# Boutique · portée en cases

Maquette du 13 décembre 2026 sur la v0.323. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Portée de l’archer et de la sentinelle](essais/portee_comparatif_v0323/Sentinelle.png)

[Portée courte](essais/portee_comparatif_v0323/Piquier.png) · [Comparaison au renfort choisi](essais/portee_comparatif_v0323/Renfort.png)

## Lecture

Chaque segment représente une case. Les deux colonnes conservent la même échelle sur toutes les fiches. Le chiffre reste la référence exacte. La jauge représente uniquement la portée de tir au niveau 1 sans bonus. Le rayon des auras et celui des explosions gardent leurs propres lignes.

## Intégration proposée

Sur la ligne Portée en cases, placer les jauges à x 368 et 668 dans le panneau, y de la ligne + 10. Sept segments de 16 × 7 px espacés de 2 px. Fond #3b554e, remplissage #97d8d4. Arrondir la fraction au pixel le plus proche. Sept cases correspondent au maximum du catalogue actuel au niveau 1. Si ce maximum augmente, adapter ensemble les deux échelles sur toutes les fiches. Réutiliser les valeurs de portée déjà affichées après chaque navigation ou changement de référence.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification de 1 700 jauges, dont les 760 couples de recrues distinctes des deux factions. Contrôle des pixels sur les 40 fiches et quatre captures de bascule entre les deux vues. Aucun changement dans le jeu.
