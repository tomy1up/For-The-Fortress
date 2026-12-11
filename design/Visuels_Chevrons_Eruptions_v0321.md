# Médaillon et chevrons des Éruptions

Comparaison sur la v0.321. Le 11 décembre 2026, le porteur a décidé de conserver le médaillon actuel, sans ajouter les chevrons.

![Trois scènes à taille de jeu pendant la naissance des Braises](essais/chevrons_eruptions_v0321/Medaillon_et_chevrons.png)

Le médaillon reste visible au-dessus de l’unité visée lorsque les Braises et leurs effets arrivent près du défenseur. Les chevrons renforcent brièvement le contour orange du socle. Le médaillon donne déjà le point de lecture, surtout sur le terrain clair de la mission 113, où son fond sombre l’isole du décor. Au vu de ce comparatif, la proposition est de conserver le repère actuel pour le prototype.

## Contrôles de l’atelier

Les missions 77 et 80 en Normal et 113 en Héroïque ont été rejouées en atelier dans les deux factions, avec trois défenseurs et un Golem provoqué près du socle visé. L’atelier compare trois temps de lecture sur chaque scène, avant la dernière seconde d’annonce, à la naissance des Braises et pendant la désactivation.

Les 18 paires de captures ont été comparées. Dans les six paires pendant la dernière seconde, les différences de pixels restent aux deux extrémités du socle. Les douze autres paires sont identiques. Les chevrons de l’essai entrent dans le tri au point d’appui du défenseur, derrière les unités plus proches. Les événements et l’état du combat restent identiques. Les suites ciblées `test_eruption_badge_v289.gd` et `test_board_depth_v287.gd` passent sur le jeu actuel (53 615 contrôles Godot et 17 contrôles Python).
