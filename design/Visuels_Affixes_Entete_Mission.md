# Affixe du biome et rappel héroïque en mission

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Comparatif de l’en-tête à taille de jeu](essais/affixes_entete_v0295/Affixes_avant_apres.png)

[Voir la tempête en combat alors que le rappel est scellé](essais/affixes_entete_v0295/Tempete_et_rappel_scelle.png)

Sous le nom de la carte, chaque cadre rattache une image à son affixe. L’affixe du biome a un cadre brun doré et le rappel un cadre violet. Après l’acquisition du Sceau des anciens, le rappel garde son nom et reçoit un sceau accompagné de « Scellé ». Le rappel reste identifiable lorsqu’il est annulé. Le bandeau temporaire qui annonce un effet en combat continue d’indiquer son compte à rebours.

## Pour l’intégration

Utiliser cette variante lorsqu’un rappel d’affixe est prévu. Démarrer à (34, 96) dans l’interface 1 280 × 800. Chaque cadre fait 22 px de haut, avec un pictogramme de 18 px, un nom en 13 px et 8 px de marge droite après le texte. Laisser 7 px entre les deux cadres. Réutiliser les pictogrammes de l’interface et `sceau_24`, rendu à 16 px. Attribuer une infobulle distincte à chaque cadre avec la règle existante de son affixe. Conserver l’indication de délai pour les rappels temporaires et l’explication de l’annulation par le Sceau des anciens. Les Vents contraires restent un effet permanent.

Afficher « Scellé » lorsque `recalled_affix` est renseigné et `active_recalled_affix()` est vide. Atténuer alors uniquement l’icône du rappel. Le bandeau de combat, les avertissements sur les unités et les effets sur le plateau suivent leur affichage actuel.

## Contrôles

Vingt captures comparées sur les missions 1 et 101 pour les deux factions. Les paires sans rappel en Normal sont identiques. Les autres paires diffèrent seulement sur la ligne sous le nom de la carte. Sur la mission 101 Héroïque, le Sceau annule les Éruptions rappelées et la Tempête de sable reste active. Les rapports concordent avant et après l’application de la maquette. Les suites de référence du bandeau et des rappels héroïques passent 7 665 contrôles. Les autres couples d’affixes et le survol final restent à vérifier au branchement.
