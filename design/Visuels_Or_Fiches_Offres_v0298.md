# Or de combat versé au choix d’un bonus

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Solde et versement dans les fiches de Trésor de guerre et Fortune royale](essais/bonus_or_offres_v0298/Or_de_combat_Comparatif.png)

[Voir la fiche complète de Fortune royale côté Horde](essais/bonus_or_offres_v0298/Fortune_royale_Or_Horde.png)

Le cartouche réunit le solde d’or de combat, le versement et le nouveau total. Les pièces reprennent l’icône du panneau de mission. Pour Fortune royale, le cartouche prend la place du repère de versement seul au-dessus des colonnes de prix. Trésor de guerre présente uniquement le cartouche dans cette zone.

## Pour l’intégration

- Prendre le solde avant et après dans `bonus_preview`, avec le versement mis en évidence entre les deux. Mesurer les libellés de 16 px pour ajuster le cadre de 36 px de haut. Garder les montants entiers et l’icône d’or de combat.
- Afficher pour R-42 et R-59 lorsque le versement est immédiat. Les intérêts de fin de vague suivent leur règle propre et ne font pas partie du solde projeté au choix.
- Avec Fortune royale, garder la comparaison des prix sous le cartouche, dans la zone de défilement actuelle. La maquette montre cinq recrues, y compris le renfort de boutique et l’unité héroïque.

## Contrôles de l’atelier

24 captures sur les deux offres dans les deux factions, avec des soldes de 0, 85 et 1 234 567 or. Les douze soldes annoncés correspondent aux choix réels. Les 48 lignes de prix de Fortune royale tiennent sous le cartouche et les tarifs affichés correspondent à ceux appliqués après le choix. Les douze comparaisons d’images limitent les changements à la zone d’aperçu. Les deux suites ciblées passent avec 449 contrôles Godot et 17 contrôles Python.
