# Bonus de composition dans le détail des offres

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison des trois bonus pour une même défense](essais/bonus_composition_offre_v0299/Bonus_composition_Comparatif.png)

[Voir la fiche complète avec six défenseurs côté Horde](essais/bonus_composition_offre_v0299/Superiorite_numerique_Horde.png)

L’aperçu montre ce que chaque bonus compte, les types pour Armée variée, les familles pour Doctrine unique, et tous les défenseurs pour Supériorité numérique. Avec deux archers et une sentinelle, on voit deux types, une famille et trois unités. Le résultat en dégâts figure à côté du compteur.

## Pour l’intégration

- Afficher cet aperçu dans R-28, H-08 et H-09. Compter les types, les familles ou les défenseurs d’après le modèle et appliquer les gains des règles en cours. Les unités d’une même famille peuvent avoir des types distincts. Pour Armée variée, un portrait de type et le nombre d’exemplaires suffisent. Pour Doctrine unique, regrouper les portraits au sein de leur famille.
- Afficher les groupes dans des cadres de 70 px de haut à largeur variable, avec 11 px entre eux. Conserver les statistiques de dégâts par défenseur sous l’aperçu et les boutons de choix et de retour.

## Contrôles de l’atelier

44 captures et 22 choix sur les deux factions avec zéro, trois ou six défenseurs, dont des recrues de boutique de la même famille qu’une unité de base. Vérification du bonus obtenu après le choix, avec les taux actuels et les anciens taux héroïques. Les 22 comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 1 745 contrôles Godot et 17 contrôles Python.
