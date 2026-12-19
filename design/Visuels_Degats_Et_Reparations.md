# Dégâts et réparations sur la même fin de vague

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison à taille de jeu des dégâts et réparations sur la même fin de vague](essais/degats_soin_v0295/Degats_et_reparations.png)

Une réparation peut compenser les dégâts du dernier passage sur la même mise à jour. Le cartouche rouge indique la perte réellement subie, la pastille verte indique le soin, et le compteur indique les PV après les deux opérations. Un passage bloqué montre la Herse quand elle intervient, avec une seule pastille de soin si le bonus Réparations se déclenche.

## Pour l’intégration

- Le cartouche publié repose sur la baisse nette entre deux lectures des PV. En cas de compensation, cette baisse est nulle ou négative et le cartouche de dégâts disparaît. Pour le retour visuel, lire le total des dégâts de passage réellement appliqués avant les soins. L’atelier vérifie cette valeur avec `damage_taken` du relevé de vague, initialisé avant les arrivées du scénario.
- En jeu, un relevé de vague entier ne suffit pas pour déclencher un signal à chaque mise à jour. Utiliser un événement de dégâts de passage ou relever l’incrément du compteur à travers la clôture du relevé. Conserver les deux montants distincts. Un passage bloqué sans perte laisse le cartouche rouge absent.
- Cette proposition utilise le cartouche publié. Le cartouche compact des arrivées groupées reste indépendant. Au branchement, contrôler la pause, la vitesse accélérée et les transitions vers les écrans de choix ou de bilan.

## Contrôles de l’atelier

Six fins de vague jouées dans le moteur, trois par faction. Les exercices partent de 12 PV. Un dégât et deux PV rendus donnent 13 PV, deux dégâts et deux PV rendus donnent 12 PV, et une arrivée bloquée laisse les réparations remonter la forteresse à 14 PV. 24 captures à taille de jeu. Deux suites ciblées réussies, 458 contrôles Godot et 17 tests Python.
