# Vol d’or du Crabe pilleur dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Trois réserves d’or, dont un passage fatal](essais/crabe_inspection_v0295/Crabe_trois_etats.png)

[Voir le Crabe pilleur sur le plateau entier](essais/crabe_inspection_v0295/Crabe_taille_native.png)

La fiche indique combien d’or le Crabe peut emporter s’il franchit la défense de la forteresse. Le montant suit le solde d’or de combat, plafonné à 20. Si la réserve est vide, la pastille affiche « Aucun or à voler ». Le texte de menace et le butin obtenu en éliminant le Crabe restent visibles.

## Pour l’intégration

Sur la ligne de statut, utiliser un cadre de 22 px de haut et reprendre le pictogramme `or_16`. À chaque rafraîchissement, lire la réserve d’or de combat et la limiter à `Model.Attackers.CRAB_THEFT`. Utiliser le libellé conditionnel « si passage réussi ». La valeur décrit le vol possible à cet instant. La Herse et la Muraille vivante peuvent empêcher le passage effectif et le solde peut évoluer avant l’arrivée. Réserver la place adjacente aux autres statuts. Les PV restent affichés en entiers.

## Contrôles

Vingt-quatre captures sur la mission 171 dans les deux factions. L’atelier a contrôlé les vols avec 100, 7 et 0 or, l’arrivée fatale et le passage bloqué par la Herse. Dans chaque cas, les PV et l’or après l’arrivée concordent avec les événements du jeu. Les captures du fantassin témoin sont identiques. Les autres différences se limitent à la ligne de statut. Les deux suites ciblées totalisent 1 060 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
