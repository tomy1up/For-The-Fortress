# Champions et boss dans le détail des offres

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison des effets contre un champion mutant et le boss](essais/bonus_champions_offre_v0299/Bonus_champions_Comparatif.png)

[Voir la fiche complète de Prime des champions côté Horde](essais/bonus_champions_offre_v0299/Prime_champions_Horde.png)

La fiche présente un champion mutant et le boss final côte à côte. Chasseur de champions augmente les dégâts contre les deux. Prime des champions ajoute de l’or au butin du mutant et affiche le butin du boss comme inchangé. La présentation est la même dans les deux factions, avec les portraits des ennemis rencontrés par chacune.

## Pour l’intégration

- Afficher cet aperçu dans H-01 et H-02. Utiliser les taux de la partie. Les règles actuelles accordent +100 % de dégâts ou +50 or, les anciennes +60 % ou +30 or.
- Identifier le champion par son pictogramme et employer le portrait du boss de la faction adverse. Les exemples de dégâts partent d’un tir direct de 20 dégâts de base. L’exemple de prime utilise le butin d’un fantassin ou d’un guerrier transformé en champion, avec son doublement de butin inclus. Garder la mention d’exemple, car le gain total varie selon l’ennemi et les autres modificateurs.
- Deux cadres de 460 × 112 px. Garder la description en tête de fiche et les boutons de choix et de retour.

## Contrôles de l’atelier

Seize captures dans les deux factions, avec les règles actuelles et historiques. 48 cas moteur avec et sans bonus sur un ennemi ordinaire, un champion mutant et le boss. Les tests comparent les dégâts et le butin observé après une élimination, sans affixe de butin dans la maquette. Les huit comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 1 558 contrôles Godot et 17 contrôles Python.
