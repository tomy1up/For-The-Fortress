# Effets temporaires dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et présentée le 4 décembre 2026 puis acceptée pour le prototype par le porteur, à brancher.

![Cumul et expiration des effets à taille de jeu](essais/effets_temporaires_v0295/Effets_et_expiration.png)

[Voir les repères sur le plateau entier](essais/effets_temporaires_v0295/Effets_taille_native.png)

La fiche indique le temps restant pour le ralentissement, la marque, le pillage et l’état volatile. La marque, le pillage et la volatilité réutilisent les pictogrammes du plateau. Les pastilles s’affichent à leur apparition visuelle et disparaissent individuellement à l’expiration de leur effet.

## Pour l’intégration

Reprendre `View.enemy_badges(enemy, elapsed, shots)` pour la marque, le pillage et la volatilité. Pour le ralentissement, combiner sa date de fin et `slow_display_pending` pour respecter l’arrivée du projectile. Lire les échéances `slow_until`, `marked_until`, `loot_until` et `volatile_until`. Afficher les secondes de combat restantes, arrondies à l’entier supérieur. Garder la synchronisation visuelle existante quand un effet est renouvelé.

Placer les cadres de 22 px après le dernier statut déjà affiché dans la fiche. Espacer les cadres de 5 px. Replier la rangée sur 26 px dès que le cadre suivant dépasserait la marge droite de 10 px, puis adapter la hauteur de la fiche. Réutiliser les textures `FX_MARK`, `FX_LOOT`, `FX_VOLATILE` et `ralentissement_24`. Les repères du plateau et leurs profondeurs suivent leur affichage actuel.

## Contrôles

Vingt captures à taille de jeu, dans les deux factions, en atelier sur la carte du Gué. Les scénarios préparés couvrent l’attente avant la première apparition, la marque seule, quatre effets cumulés, deux effets restants puis leur expiration complète. Les quatre paires où aucune pastille ne doit apparaître sont identiques. Les autres différences se limitent à la fiche. Les trois suites ciblées de référence totalisent 381 contrôles réussis. Le branchement et les combinaisons par-dessus les autres maquettes de fiches restent à vérifier après validation.
