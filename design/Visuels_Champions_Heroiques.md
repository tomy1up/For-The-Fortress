# Icônes et aura des champions héroïques

Proposition du 28 novembre 2026 sur la v0.263. Les douze traits reçoivent chacun une silhouette et une couleur sur un fond sombre. La hâte se lit par deux chevrons, le soigneur par une croix, le Pillard par une tour et le Revenant par une flèche au-dessus d’une tombe. Les couleurs reprennent celles des pastilles actuelles, avec des tons clairs pour les petits détails. Les traits restent à gauche des PV dans le même ordre.

L’aura proposée remplace l’ellipse pleine par un anneau segmenté au sol. Le premier trait colore l’anneau externe. Quand un second trait est présent, un anneau plus fin prend sa couleur.

- [Les douze pictogrammes, agrandis et à 11 px](essais/champions_v0263/Traits_champions.png)
- [Comparatif en combat, un et deux traits](essais/champions_v0263/Champions_avant_apres.jpg)

## Branchement proposé

- `prototype/assets/effects/champions/traits.png` est une planche de 144 × 11 px. Douze cellules de 11 × 11 séparées par une colonne transparente. L’ordre est celui de `Champions.TRAITS`. Prendre la cellule à `index * 12` et dessiner à l’échelle native, avec une origine arrondie au pixel. Le premier pictogramme garde son centre à gauche des PV, les suivants sont espacés de 11 px. Conserver la lettre pour un identifiant inconnu ou en l’absence de la planche.
- `prototype/assets/effects/champions/aura.png` est une texture blanche transparente de 80 × 36 px. L’essai la dessine au sol dans un rectangle de 44 × 19,8 px avant application de l’échelle de l’ennemi, au centre de l’ombre. La teinte reprend la couleur du premier trait. Pour deux traits, dessiner le même contour à 77 % de la taille avec la seconde couleur. Le contour externe pulse en temps de combat.
- Les deux PNG ont été branchés dans une copie isolée. Inclure les ressources dans le paquet lors du branchement. Les jauges, fiches de survol et règles de combat restent telles qu’en v0.263.

## Contrôles

182 captures v0.263. En Héroïque, le Cœur de la Nécropole a été testé avec les deux factions et quatre graines pour les vagues 3, 5 et 7 à 10. Chaque pictogramme a été retrouvé et vérifié dans les pixels des captures des deux factions. Les doubles traits ont été comparés à la v0.263 avec la même graine. Deux captures supplémentaires sur la mission 191 en Normal vérifient l’absence de ces nouveaux marqueurs. Tests Champions, Rappels et Bonus héroïques réussis, soit 3 851 contrôles. Icônes et aura validées le 28 novembre 2026. Branchement à effectuer par Claude Code.
