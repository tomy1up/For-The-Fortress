# Dernier souffle dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Aperçu du sauvetage de la forteresse dans les deux factions](essais/bonus_souffle_offre_v0298/Dernier_souffle_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_souffle_offre_v0298/Dernier_souffle_Horde.png)

La fiche montre à quel moment le bonus intervient et combien de PV la forteresse conserve après le coup fatal. À partir d’un plafond de 20 PV, l’Alliance remonte à 11/20 PV et la Horde à 26/26 PV avec les règles actuelles. La mention « Une fois par partie » reste visible avec l’aperçu.

## Pour l’intégration

- Afficher cet aperçu dans l’offre R-53, à la place du rappel redondant de la règle dans la zone d’aperçu. Conserver la description de la version de faction en haut.
- Projeter le résultat du déclenchement avec le plafond actuel comme référence pour la situation et la règle de faction en vigueur. L’Alliance remonte jusqu’à 11 PV dans la limite de son maximum. La Horde gagne 6 PV maximum et récupère tous ses PV avec les règles depuis la v0.271. La Horde historique suit la règle de l’Alliance.
- Utiliser des cadres de 307 × 86 px et deux fonds de jauge à la même échelle, basée sur le plus grand plafond du scénario. Garder les nombres de PV entiers. La fiche du bonus acquis conserve sa pastille de disponibilité ou d’usage.

## Contrôles de l’atelier

Seize captures et huit choix dans les deux factions. Plafonds de 1, 6 et 20 PV testés, ainsi que l’ancienne règle de la Horde. Le choix n’accorde aucun soin immédiat dans les scénarios. Le premier coup fatal provoqué sur la route donne les PV annoncés et un nouvel impact fatal provoque la défaite. Les huit comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 450 contrôles Godot et 17 contrôles Python.
