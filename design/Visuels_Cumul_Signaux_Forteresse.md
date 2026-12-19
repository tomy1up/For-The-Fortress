# Placement simultané des signaux près de la forteresse

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison à taille de jeu du placement de la Herse près du vol d’or](essais/cumul_forteresse_v0295/Signaux_forteresse.gif)

Deux ennemis arrivent sur la même mise à jour. La Herse bloque le premier. Le Crabe pilleur passe, fait perdre un PV et vole de l’or. Les retours de dégâts et de vol occupent leurs positions du jeu. Lorsque le cercle de protection serait trop proche de la pastille de vol, la maquette le décale sous celle-ci, du même côté de la forteresse.

## Réglages pour le prototype

- À l’apparition du signal de protection, tester son rayon maximal de 18 px contre les cartouches de vol visibles. Si la place habituelle est occupée, essayer le même côté, sous le dernier cartouche, avec au moins 6 px d’écart. Conserver la place choisie jusqu’au fondu.
- En l’absence de vol effectif, garder le placement habituel. Garder la couleur et le pictogramme de la protection qui a servi.
- Les signaux près du bâtiment sont des annotations d’écran. Au branchement, vérifier le placement de repli sur le bord opposé, la jauge, les barres d’ennemis et les décorations. Essayer également l’arrivée dans l’ordre inverse, plusieurs vols proches, le Dernier souffle et la vitesse accélérée.
- Le visuel utilise le cartouche de dégâts publié. La proposition de cartouche compact pour les groupes reste indépendante.

## Contrôles de l’atelier

Six scénarios, trois par faction, et 58 captures. Le moteur a produit le blocage de la Herse, la perte d’un PV et le vol effectif de 20 or dans le scénario de cumul. À zéro or, le signal de protection reste au placement d’origine. Sans Herse, seuls les retours du passage et du vol apparaissent. Le rapprochement des réserves de dessin est mesuré dans l’essai initial et disparaît dans la proposition. Après fondu, le rendu retrouve le témoin. Le GIF isole le placement et l’animation du blocage sur un état capturé du combat.
Deux suites ciblées réussies, 1 015 contrôles Godot et 17 tests Python.
