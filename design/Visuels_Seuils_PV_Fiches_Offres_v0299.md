# Seuils de PV ennemis dans le détail des offres

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison des seuils de Premier sang et Coup de grâce](essais/bonus_seuils_pv_v0299/Seuils_PV_Comparatif.png)

[Voir la fiche complète de Coup de grâce](essais/bonus_seuils_pv_v0299/Coup_de_grace_Horde.png)

Deux jauges illustrent les états de part et d’autre de la condition pour un ennemi d’exemple à 100 PV maximum. Premier sang montre 100 et 99 PV, avec les dégâts directs côté Alliance et tous les dégâts côté Horde avec les règles actuelles. Coup de grâce montre 50 et 49 PV pour rendre la limite stricte visible.

## Pour l’intégration

- Afficher cet aperçu dans R-31 et R-32. Garder la description et indiquer que les deux jauges sont des exemples. La formulation « PV au maximum » suit le test du modèle sur les PV de la cible au moment du coup.
- Afficher les PV en nombres entiers. Conserver la précision du modèle pour évaluer la condition et respecter les valeurs par faction et version des règles. Utiliser les mêmes valeurs dans la description et dans l’aperçu quand les règles historiques sont présentées.
- Deux cadres de 414 × 125 px, séparés de 20 px, avec une jauge de 384 px chacun. Seul l’état qui donne le bonus est mis en évidence.

## Contrôles de l’atelier

Dix captures sur les deux factions et l’ancienne règle de Premier sang côté Horde. 225 évaluations de la règle moteur avec des PV maximum entiers ou fractionnaires, trois composantes de dégâts et des états avant, sur et après les seuils. Les cinq comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 450 contrôles Godot et 17 contrôles Python.
