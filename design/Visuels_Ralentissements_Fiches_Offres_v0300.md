# Chausse-trappes et Temps suspendu dans le détail des offres

Maquette contrôlée sur le Gué en v0.300, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison des durées au premier tir direct](essais/bonus_ralentissement_offre_v0300/Ralentissements_Comparatif.png)

[Voir Temps suspendu avec le Mage de givre côté Alliance](essais/bonus_ralentissement_offre_v0300/Temps_suspendu_Alliance.png)

La frise part du premier tir direct reçu par l’ennemi. À vitesse ×0,6, Chausse-trappes dure 3 s et Temps suspendu dure 8 s. Les deux frises partagent la même échelle. Sous celle de Temps suspendu, un portrait montre l’autre effet du bonus sur un défenseur qui ralentit déjà ses cibles.

## Pour l’intégration

- Afficher cet aperçu dans R-40 et R-60 avec la règle du premier tir direct. Pour les relectures historiques, conserver leur règle de ralentissement à l’apparition et leurs durées propres. Garder la description et les boutons de choix et de retour.
- Cadre de 652 × 116 px. La ligne de temps de 605 px représente 8 s dans les règles actuelles. Marquer la fin de cet effet. Un nouveau tir ne renouvelle pas ce ralentissement. Les champions Insensibles y résistent.
- Avec Temps suspendu, distinguer la durée de 8 s de l’effet au premier tir et le facteur ×1,5 sur la durée des ralentissements propres aux défenseurs. Utiliser les changements de durée de `bonus_preview` pour identifier les défenseurs déjà présents. Si aucun n’est éligible, conserver l’information de durée pour les futures recrues.

## Contrôles de l’atelier

Huit captures et quatre choix dans les deux factions. Vérification du premier tir, du second tir, de la fin de l’effet et de l’immunité d’un champion Insensible. Le Mage de givre et le Chaman des marais passent de 3 à 4,5 s de ralentissement sous Temps suspendu. Les quatre comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 54 214 contrôles Godot et 17 contrôles Python.
