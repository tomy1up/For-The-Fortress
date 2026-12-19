# Sceau des anciens dans le détail de l’offre

Maquette contrôlée en v0.320 sur les missions héroïques 31, 32 et 113, acceptée pour le prototype par le porteur le 10 décembre 2026, à intégrer.

![Aperçu des effets sur les rappels et l’affixe du biome](essais/bonus_sceau_offre_v0320/Sceau_des_anciens_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_sceau_offre_v0320/Sceau_des_anciens_Horde.png)

La fiche présente les effets qui concernent la mission. En 113, le Sceau annule les Éruptions rappelées et ramène les PV du Bouquetin des crêtes de 150 à 60 avant mutation dans l’exemple Alliance. La Tempête de sable reste active. En 32, le Sceau annule la Crue, tandis que les Vents contraires restent actifs. Les dégâts des défenseurs augmentent de 15 % avec les règles actuelles et le détail chiffré reste visible.

## Pour l’intégration

- Afficher cet aperçu dans H-04. Lire les attaquants et l’affixe rappelés dans les données de la mission. Conserver un repère distinct pour l’affixe propre au biome. Une mission peut n’avoir qu’un rappel d’attaquant ou qu’un rappel d’affixe.
- Appliquer le facteur de PV du modèle aux PV à l’apparition avant mutation. Afficher des nombres entiers et conserver la précision des calculs. Utiliser les paramètres en vigueur pour le gain des défenseurs et la réduction des PV rappelés, y compris les valeurs historiques.
- Reprendre trois cadres de 307 × 115 px au plus, au pas de 326 px. Conserver la description, les boutons et les lignes de dégâts par défenseur sous l’aperçu.

## Contrôles de l’atelier

Seize captures et huit choix dans les deux factions. Couverture d’un attaquant rappelé seul, d’un affixe rappelé seul et des deux ensemble, avec leurs affixes de biome actifs. Le moteur confirme l’annulation du rappel, la conservation de l’affixe du biome, les PV à l’apparition et le gain de dégâts, y compris avec les anciennes règles. Les huit comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 3 760 contrôles Godot et 17 contrôles Python.
