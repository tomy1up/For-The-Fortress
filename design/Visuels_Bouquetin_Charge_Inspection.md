# Charge du Bouquetin dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Charge disponible, active puis utilisée](essais/bouquetin_inspection_v0295/Bouquetin_trois_etats.png)

[Voir la charge sur le plateau entier](essais/bouquetin_inspection_v0295/Bouquetin_taille_native.png)

Un trait sur la jauge de vie marque le seuil tant que la charge est disponible. La pastille indique ensuite « Charge · Vitesse +70 % » pendant l’accélération, puis « Charge utilisée ». Le Bouquetin ne déclenche la charge qu’une fois et seulement sous la moitié de ses PV.

## Pour l’intégration

Sur la ligne de statut, utiliser un cadre de 22 px de haut et reprendre le pictogramme `si_rapides_16` de la prévision. Relier les trois états à `charged`, `boost_start` et `boost_until`. Lire le seuil dans `Attackers.CHARGE_THRESHOLD` et le bonus pendant la charge dans `boost_rate`. La valeur décrit le bonus de la charge, qui peut coexister avec d’autres effets de vitesse.

Avant la charge, poser le trait à la fraction du seuil sur la jauge réelle. Il mesure 2 px de large et la hauteur de la jauge, avec un soutien sombre d’un pixel. Retirer le trait dès le déclenchement. Afficher les PV en entiers et continuer à calculer la largeur de la jauge et le déclenchement avec les PV réels.

## Contrôles

Vingt captures dans les deux factions sur la mission 31. L’atelier utilise les dégâts du modèle pour atteindre exactement le seuil, passer en dessous et frapper à nouveau après la charge. L’avance en distance correspond au bonus pendant la charge et au retour à la marche à son expiration. Les captures du fantassin témoin sont identiques. Les autres différences se limitent à la ligne de statut et au trait de seuil. Les deux suites ciblées totalisent 1 060 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
