# Dunes et ruines dans les miniatures du désert

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (3c6a8f88), à brancher.

![Avant-après à taille de jeu](essais/miniatures_desert_v0275/Miniatures_desert_avant_apres.png)

[Écran complet de la Pyramide Ensablée](essais/miniatures_desert_v0275/Mission_120_ecran_complet.png)

## Dessin essayé

Les missions 101 à 120 reprennent les rides de sable et trois décors du plateau. Les colonnes et les pans de mur marquent les premiers sites. Le sphinx caractérise la mission 116 et la pyramide la mission 120.

Pour `desert`, dessiner `DecorArt.overlay("desert")` avant la chaussée, avec le même calage et la même réduction que dans les [miniatures volcaniques](Visuels_Miniatures_Volcan.md). Garder l’opacité du calque de sable.

Choisir trois pièces dans `DecorArt.props()` selon la méthode de placement des [miniatures de la nécropole](Visuels_Miniatures_Necropole.md). Donner la priorité à la pyramide et au sphinx, puis aux obélisques, citernes et sarcophages, puis aux autres pièces. Au sein du même passage, examiner chaque modèle avant une seconde occurrence. Dessiner après la chaussée et sous les repères. Les pièces gardent leur rôle décoratif.

## Contrôles

Vingt captures dans les deux factions couvrent les missions 101, 108, 116 et 120, ainsi que la mission volcanique 80 en témoin. Les paires de la mission 80 concordent pixel par pixel. Les différences sur les cartes du désert restent dans la miniature. Trois placements par mission ont été vérifiés sur les vingt cartes du biome dans les deux factions. Les suites de l’aperçu de campagne, du décor et de la Tempête de sable passent avec 40 125 contrôles réussis.
