# Régénération de Gueule-de-Vase dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Trois états de régénération à taille de jeu](essais/gueule_soins_v0295/Regeneration_avant_apres.png)

[Voir la régénération et les remous sur le plateau entier](essais/gueule_soins_v0295/Regeneration_taille_native.png)

La fiche indique si Gueule-de-Vase est au sec, récupère des PV ou se trouve dans l’eau à pleine vie. Le pictogramme de soin apparaît pendant la récupération. Le pictogramme du marais accompagne les deux autres états. Une malédiction en cours garde sa pastille violette.

## Pour l’intégration

Sur la ligne de statut, utiliser des cadres de 22 px de haut séparés de 5 px. Placer le pictogramme à (5, 3) dans un carré de 16 px et le libellé en 12 px à x = 25. Utiliser `biome_marais_24`, `soin_24` et `malediction_16`. Atténuer le pictogramme du marais sur la chaussée sèche.

Vérifier `model.enemy_in_water(enemy)` pour déterminer si la créature est sur un tronçon inondé. Dans l’eau, afficher le soin uniquement lorsque `hp < max_hp` et lire le taux dans `Drowned.REGEN_PER_SECOND`. L’indication doit s’actualiser si le joueur continue à survoler l’ennemi pendant le passage terre-eau. La pastille est dans la fiche. Les remous restent attachés aux pieds de l’unité et suivent leur profondeur actuelle.

## Contrôles

Vingt captures à taille de jeu sur la carte des Eaux Mortes, dans les deux factions. Une créature blessée suit le tracé du jeu avant le premier tronçon, à l’entrée dans l’eau, jusqu’aux PV maximum, puis à la sortie. Un loup sur le même tronçon sert de témoin. Les captures ne diffèrent que sur la ligne de statut de Gueule-de-Vase et la maquette ne change aucun PV. Les suites de référence de la régénération et de l’inspection passent 353 contrôles. Le branchement et la vérification en campagne restent à faire après validation.
