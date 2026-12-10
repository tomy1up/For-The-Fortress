# Capacités des attaquants dans la prévision de vague

Maquette contrôlée sur la v0.295 et présentée le 5 décembre 2026 pour avis.

Acceptée pour le prototype le 9 décembre et intégrée en v0.320. [Fiche de branchement](Reperes_v0320.md)

![Trois capacités visibles avant le départ et cas d’une menace fatale](essais/capacites_prevision_v0295/Capacites_avant_apres.png)

[Voir le Revenant dans la prévision héroïque à trois entrées](essais/capacites_prevision_v0295/Capacites_taille_native.png)

La prévision signale trois capacités propres aux attaquants. Le bouclier bleu désigne la protection de la Gardienne, le soin indique la régénération de Gueule-de-Vase dans l’eau et le pictogramme violet annonce la relève du Revenant. Ces repères reprennent les symboles proposés dans les fiches d’inspection. Le survol du groupe conserve sa règle complète. Les captures de la proposition ont été régénérées avec les [PV affichés en entiers](Visuels_PV_Entiers.md), selon la décision du porteur.

## Pour l’intégration

Associer les repères à `Banks.GUARD_TYPE`, `Drowned.TYPE` et `Revenant.TYPE`. Utiliser le bouclier de la maquette de la Gardienne, `soin_24` et la cellule `revenant` de la planche des traits. Le cadre fait 18 px de haut à y = 20 de la ligne, aligné à son bord droit. Le libellé est en 10 px. Les repères laissent passer la souris et n’interfèrent pas avec les puces d’entrée ni l’espace de chronologie.

Mesurer le texte réel de menace et lui laisser au moins 6 px avant le cadre. Quand l’espace manque, afficher le pictogramme seul dans un cadre de 20 × 18 px. Si cet espace est lui-même insuffisant sur un affichage futur, garder la règle au survol et la menace intégrale. Aucune capacité n’est déduite d’un portrait ou d’un nom traduit. Le repère annonce la capacité du groupe. Son activation en combat dépend de l’ennemi et de son environnement.

## Contrôles

Vingt-quatre captures dans les deux factions sur les missions 1, 11, 51 et 197, dont des prévisions à 1 PV de forteresse et une vague héroïque chargée à trois entrées. Les paires sans capacité signalée sont identiques. Les différences des captures corrigées se limitent aux cadres de capacité et au format d’affichage des PV. Les valeurs de combat, les lignes d’entrée, les infobulles et les dimensions de prévision concordent avant et après. Les trois suites ciblées totalisent 2 884 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
