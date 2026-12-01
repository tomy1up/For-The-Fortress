# Pins et rochers dans les miniatures des Ardoises

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (f5e7b7a9), à brancher.

![Avant-après à taille de jeu](essais/miniatures_ardoises_v0275/Miniatures_ardoises_avant_apres.png)

[Écran complet du Bastion Sous le Vent](essais/miniatures_ardoises_v0275/Mission_40_ecran_complet.png)

## Dessin essayé

L’aperçu des missions 21 à 40 reprend les positions des pins et des rochers du plateau. Les terrains plus denses accueillent moins de pièces. Le Bastion Sous le Vent conserve un seul rocher dans la maquette.

Pour `mountain`, partir des placements de `scenery_for()` et des pièces de `DecorArt.slate_prop()`. Quand une carte utilise les formes vectorielles en combat, la miniature emploie les pièces des mêmes familles issues de `slate_pass` aux positions du décor de la carte. Garder le facteur et le miroir de chaque pièce. Appliquer en plus un facteur de 0,80 aux pins et de 1,35 aux rochers avant projection. Examiner les pins en premier, puis prendre jusqu’à trois pièces avec les dégagements de la [nécropole](Visuels_Miniatures_Necropole.md). Conserver la texture réduite selon la source, les dimensions et le miroir.

Dessiner après la chaussée et avant les repères. Aucun fichier image d’exécution supplémentaire.

## Contrôles

Vingt captures couvrent les missions 21, 26, 34, 40 et la mission 100 en témoin, dans les deux factions. Les deux paires du témoin concordent pixel par pixel. Les changements s’inscrivent dans la miniature et gardent les données de campagne et les routes. Les vingt cartes ont été contrôlées dans les deux factions. La maquette retient trois pièces sur dix-huit cartes, deux sur la 30 et une sur la 40.

Les suites ciblées passent avec 7 911 contrôles réussis (aperçu de campagne, décor de terrain, Vents contraires).
